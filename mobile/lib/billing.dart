// Pagos por negocio (cobranza informativa). Etiquetas, calendario para la
// vista previa del formulario y el mensaje de WhatsApp. El estado real lo
// calcula el backend (`GET /admin/billing/accounts/:app/:businessId`); aquí
// solo se replica el calendario para mostrar "Cubre: dic 2026 – feb 2027"
// antes de guardar. Nada de esto bloquea al negocio.

import 'package:flutter/foundation.dart';

import 'format.dart';

/// Sube cada vez que se guarda un plan o un pago. La pantalla de pagos y la
/// tarjeta del detalle lo escuchan y recargan del servidor, aunque se hayan
/// vuelto a montar mientras la hoja estaba abierta (p. ej. tras el bloqueo).
final billingRevision = ValueNotifier<int>(0);

/// Avisa que cambió algo de cobranza.
void notifyBillingChanged() => billingRevision.value++;

String billingStatusLabel(Json status) {
  final overdue = (status['overduePeriods'] as num?)?.toInt() ?? 0;
  final ahead = (status['periodsAhead'] as num?)?.toInt() ?? 0;
  final days = (status['daysUntilDue'] as num?)?.toInt();
  return switch (text(status['status'])) {
    'overdue' => overdue > 1 ? 'Vencido · $overdue' : 'Vencido',
    'due_soon' => days == 0 ? 'Vence hoy' : 'Vence pronto',
    'ahead' => ahead > 1 ? 'Adelantado · $ahead' : 'Adelantado',
    'current' => 'Al corriente',
    'paused' => 'Pausado',
    _ => 'Sin plan',
  };
}

String billingStatusTone(Json status) => switch (text(status['status'])) {
  'overdue' => 'danger',
  'due_soon' => 'warning',
  'ahead' || 'current' => 'success',
  _ => 'neutral',
};

String frequencyLabel(Json plan) {
  final day = plan['dueDay'];
  if (plan['frequency'] == 'yearly') {
    final month = formatMonth(plan['startDate']).split(' ').first;
    return 'Anual · cada $day de $month';
  }
  return 'Mensual · cada día $day';
}

const billingMethods = <(String, String)>[
  ('transfer', 'Transferencia'),
  ('cash', 'Efectivo'),
  ('card', 'Tarjeta'),
  ('other', 'Otro'),
];

String methodLabel(dynamic method) {
  for (final (id, label) in billingMethods) {
    if (id == method) return label;
  }
  return '';
}

String periodsLabel(int n) => n == 1 ? '1 periodo' : '$n periodos';

// ----------------------------------------------------------- calendario

/// Mismo calendario que el backend (billing-schedule.ts): vencimiento en
/// `dueDay`, recortado al último día en meses cortos; anual anclado al mes
/// de `startDate`.
class BillingCalendar {
  BillingCalendar({
    required this.yearly,
    required this.dueDay,
    required this.startDate,
  });

  factory BillingCalendar.fromPlan(Json plan) => BillingCalendar(
    yearly: plan['frequency'] == 'yearly',
    dueDay: (plan['dueDay'] as num?)?.toInt() ?? 1,
    startDate: text(plan['startDate']),
  );

  final bool yearly;
  final int dueDay;
  final String startDate;

  int get _step => yearly ? 12 : 1;

  static int _daysIn(int year, int month0) =>
      DateTime.utc(year, month0 + 2, 0).day;

  String _dueIn(int monthIndex) {
    final year = monthIndex ~/ 12;
    final month0 = monthIndex % 12;
    final day = dueDay.clamp(1, _daysIn(year, month0));
    return toYmd(DateTime.utc(year, month0 + 1, day));
  }

  int get _firstMonth {
    final start = parseYmd(startDate) ?? DateTime.utc(2000);
    final month = start.year * 12 + start.month - 1;
    return _dueIn(month).compareTo(startDate) >= 0 ? month : month + _step;
  }

  String dueAt(int k) => _dueIn(_firstMonth + k * _step);

  int? indexOf(String ymd) {
    for (var k = 0; k < 1000; k++) {
      final due = dueAt(k);
      if (due == ymd) return k;
      if (due.compareTo(ymd) > 0) return null;
    }
    return null;
  }

  /// "dic 2026" o "dic 2026 – feb 2027" (anual: "2026" o "2026 – 2028").
  String coverLabel(String from, int periods) {
    final k = indexOf(from);
    if (k == null) return formatDay(from);
    final last = dueAt(k + periods - 1);
    String label(String ymd) => yearly ? ymd.substring(0, 4) : formatMonth(ymd);
    return periods <= 1 ? label(from) : '${label(from)} – ${label(last)}';
  }
}

/// Primer vencimiento en o después de [from] (default de "primer vencimiento").
String firstDueOnOrAfter({
  required bool yearly,
  required int dueDay,
  required String from,
}) => BillingCalendar(yearly: yearly, dueDay: dueDay, startDate: from).dueAt(0);

/// Vencimientos sin pagar que se pueden elegir como "Desde": los vencidos y
/// los próximos [ahead], sin los que ya cubre un pago vigente.
List<String> payableDues(
  Json plan,
  List<Json> payments,
  String today, {
  int ahead = 12,
}) {
  final cal = BillingCalendar.fromPlan(plan);
  final ranges = [
    for (final p in payments)
      if (p['voidedAt'] == null)
        (text(p['coversFrom']), text(p['coversUntil'])),
  ];
  bool covered(String due) =>
      ranges.any((r) => r.$1.compareTo(due) <= 0 && due.compareTo(r.$2) < 0);
  final out = <String>[];
  var future = 0;
  for (var k = 0; k < 1000 && future < ahead; k++) {
    final due = cal.dueAt(k);
    if (due.compareTo(today) >= 0) future++;
    if (!covered(due)) out.add(due);
  }
  return out;
}

// ------------------------------------------------------------- WhatsApp

/// Mensaje de recordatorio. Vencido: lo pendiente; si no, el próximo pago.
String buildReminderMessage({
  required Json plan,
  required Json status,
  required String appName,
}) {
  final contact = text(plan['contactName']).trim();
  final hello = contact.isEmpty
      ? 'Hola, te saludamos de Absolute Systems.'
      : 'Hola $contact, te saludamos de Absolute Systems.';
  final business = text(plan['businessName']);
  final overdue = (status['overduePeriods'] as num?)?.toInt() ?? 0;
  if (status['status'] == 'overdue' && overdue > 0) {
    return '$hello\n'
        'Notamos pendiente el pago de $appName para *$business*: '
        '${periodsLabel(overdue)} por *${formatMoney(status['amountDue'])}* '
        '(desde el ${formatDayLong(status['nextDueDate'])}).\n'
        'Si ya realizaste el pago, por favor compártenos tu comprobante. ¡Gracias!';
  }
  final due = status['upcomingDueDate'] ?? status['nextDueDate'];
  return '$hello\n'
      'Te recordamos que el pago de $appName para *$business* por '
      '*${formatMoney(plan['amount'])}* vence el ${formatDayLong(due)}.\n'
      '¡Gracias por tu preferencia!';
}

/// `https://wa.me/<número>?text=...`, o null si el teléfono no sirve.
Uri? whatsappUri(dynamic phone, String message) {
  final number = whatsappNumber(phone);
  if (number == null) return null;
  return Uri.https('wa.me', '/$number', {'text': message});
}
