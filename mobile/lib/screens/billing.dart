import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../billing.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'login.dart';

/// Pagos de un negocio (cualquier app). Solo para llevar orden: registrar
/// pagos o no es opcional y nunca bloquea al negocio ni sus licencias.
class BillingScreen extends StatefulWidget {
  const BillingScreen({
    super.key,
    required this.app,
    required this.businessId,
    required this.businessName,
    this.suggestedPhone,
  });
  final String app;
  final String businessId;
  final String businessName;
  final String? suggestedPhone;

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  Json? _account;
  String _error = '';
  bool _loading = true;

  String get _base =>
      '/admin/billing/accounts/${widget.app}/${Uri.encodeComponent(widget.businessId)}';

  @override
  void initState() {
    super.initState();
    billingRevision.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    billingRevision.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final api = AppScope.of(context, listen: false).session.api;
      final data = asJson(await api.get(_base));
      if (!mounted) return;
      setState(() {
        _account = data;
        _error = '';
        _loading = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _error = '$err';
        _loading = false;
      });
    }
  }

  void _apply(Json account) {
    if (mounted) setState(() => _account = account);
  }

  String get _appName {
    for (final app in AppScope.of(context, listen: false).apps) {
      if (app['slug'] == widget.app) return text(app['name']);
    }
    return widget.app == 'absolute-comanda'
        ? 'Absolute Comanda'
        : 'Absolute POS';
  }

  Json? get _plan =>
      _account?['plan'] == null ? null : asJson(_account!['plan']);
  Json get _status => asJson(_account?['status']);

  String get _businessName {
    final name = text(_plan?['businessName']);
    return name.isNotEmpty ? name : widget.businessName;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _account == null) return const Loading();
    if (_account == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: ErrorText(_error, onRetry: _load),
      );
    }
    final theme = Theme.of(context).textTheme;
    final plan = _plan;
    return PageScroll(
      onRefresh: _load,
      header: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pagos', style: theme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              '$_businessName · $_appName',
              style: monoStyle(context, size: 12.5, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
      children: plan == null ? _noPlan() : _withPlan(plan),
    );
  }

  List<Widget> _noPlan() => [
    const EmptyState(
      title: 'Este negocio no tiene plan de pago',
      message: 'Anota cuánto paga y qué día (por ejemplo, cada 15 del mes) para saber quién va al corriente y mandar recordatorios.',
      icon: Icons.event_repeat_rounded,
    ),
    const SizedBox(height: 16),
    PrimaryButton(
      'Configurar plan de pago',
      expand: true,
      icon: Icons.add_rounded,
      onPressed: _editPlan,
    ),
    const SizedBox(height: 12),
    const Muted(
      'Es opcional. No bloquea el negocio, sus cajas ni sus licencias.',
    ),
    ErrorText(_error),
  ];

  List<Widget> _withPlan(Json plan) {
    final status = _status;
    final payments = asList(_account?['payments']);
    final remind =
        status['status'] == 'overdue' || status['status'] == 'due_soon';
    return [
      Reveal(
        child: _StatusCard(plan: plan, status: status),
      ),
      const SizedBox(height: 14),
      Row(
        spacing: 10,
        children: [
          Expanded(
            child: PrimaryButton(
              'Registrar pago',
              expand: true,
              icon: Icons.add_card_rounded,
              onPressed: _registerPayment,
            ),
          ),
          Expanded(
            child: GhostButton(
              remind ? 'Recordar' : 'WhatsApp',
              expand: true,
              icon: Icons.chat_rounded,
              onPressed: _remind,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      ErrorText(_error),
      SectionLabel(
        'Plan',
        trailing: GhostButton('Editar', compact: true, onPressed: _editPlan),
      ),
      _PlanCard(plan: plan),
      const SectionLabel('Historial'),
      if (payments.isEmpty)
        const EmptyText(
          'Sin pagos registrados.',
          icon: Icons.receipt_long_outlined,
        )
      else
        ListGroup(
          children: [
            for (final p in payments)
              _PaymentRow(
                payment: p,
                plan: plan,
                onTap: () => _paymentDetail(p, plan),
              ),
          ],
        ),
      const SizedBox(height: 16),
      const Center(
        child: Muted('Solo para llevar orden: no bloquea el negocio.'),
      ),
    ];
  }

  // -------------------------------------------------------------- acciones

  Future<void> _editPlan({bool focusPhone = false}) => showSheet(
    context,
    title: _plan == null ? 'Plan de pago' : 'Editar plan de pago',
    child: _PlanForm(
      base: _base,
      app: widget.app,
      businessName: _businessName,
      plan: _plan,
      suggestedPhone: widget.suggestedPhone,
      today: text(_status['today'], toYmd(DateTime.now())),
      focusPhone: focusPhone,
      onSaved: _apply,
    ),
  );

  Future<void> _registerPayment() => showSheet(
    context,
    title: 'Registrar pago',
    child: _PaymentForm(
      base: _base,
      plan: _plan!,
      account: _account!,
      onSaved: _apply,
    ),
  );

  Future<void> _remind() async {
    final plan = _plan!;
    final message = buildReminderMessage(
      plan: plan,
      status: _status,
      appName: _appName,
    );
    final uri = whatsappUri(plan['contactPhone'], message);
    if (uri == null) {
      showToast(context, 'Agrega el WhatsApp del contacto', error: true);
      await _editPlan(focusPhone: true);
      return;
    }
    await showSheet(
      context,
      title: 'Recordar pago',
      child: _ReminderSheet(
        to: [
          if (text(plan['contactName']).isNotEmpty) text(plan['contactName']),
          text(plan['contactPhone']),
        ].join(' · '),
        message: message,
        uri: uri,
      ),
    );
  }

  Future<void> _paymentDetail(Json payment, Json plan) => showSheet(
    context,
    title: formatMoney(payment['amount']),
    child: _PaymentDetail(
      payment: payment,
      plan: plan,
      onVoid: () => _void(payment),
    ),
  );

  Future<void> _void(Json payment) async {
    final ok = await confirm(
      context,
      '¿Anular este pago? Dejará de contar para el estado, pero queda en el historial.',
      action: 'Anular',
    );
    if (!ok || !mounted) return;
    try {
      final api = AppScope.of(context, listen: false).session.api;
      final result = await api.send(
        '/admin/billing/payments/${payment['id']}/void',
        method: 'POST',
        body: const {},
      );
      _apply(asJson(result));
      notifyBillingChanged();
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        showToast(context, 'Pago anulado');
      }
    } catch (err) {
      if (mounted) showToast(context, '$err', error: true);
    }
  }
}

// ---------------------------------------------------------------- tarjetas

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.plan, required this.status});
  final Json plan;
  final Json status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final code = text(status['status']);
    final overdue = code == 'overdue';
    final days = (status['daysUntilDue'] as num?)?.toInt();
    final amount = overdue ? status['amountDue'] : plan['amount'];
    final String when;
    if (code == 'paused') {
      when = 'Seguimiento pausado: no se calculan vencimientos';
    } else if (overdue) {
      final n = (status['overduePeriods'] as num?)?.toInt() ?? 0;
      final ago = -(days ?? 0);
      when =
          'Venció el ${formatDay(status['nextDueDate'])} · ${ago == 1 ? 'hace 1 día' : 'hace $ago días'} · ${periodsLabel(n)}';
    } else if (days == 0) {
      when = 'Vence hoy, ${formatDay(status['nextDueDate'])}';
    } else {
      when =
          'Vence el ${formatDay(status['nextDueDate'])} · ${days == 1 ? 'mañana' : 'en $days días'}';
    }
    final covered = status['coveredThrough'];
    final upcoming = status['upcomingDueDate'];
    final ahead = (status['periodsAhead'] as num?)?.toInt() ?? 0;
    final border = switch (billingStatusTone(status)) {
      'danger' => AppColors.danger.withValues(alpha: 0.3),
      'warning' => AppColors.warning.withValues(alpha: 0.3),
      _ => AppColors.border,
    };
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(
                billingStatusLabel(status),
                tone: billingStatusTone(status),
              ),
              const Spacer(),
              Text(frequencyLabel(plan), style: theme.bodySmall),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            formatMoney(amount),
            style: theme.displaySmall?.copyWith(fontSize: 32, height: 1.1),
          ),
          const SizedBox(height: 6),
          Text(
            when,
            style: theme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Fact(
                  'Cubierto hasta',
                  covered == null
                      ? 'Nada aún'
                      : plan['frequency'] == 'yearly'
                      ? formatDay(covered)
                      : formatMonth(covered),
                ),
              ),
              Expanded(
                child: ahead > 0
                    ? _Fact('Adelantado', periodsLabel(ahead))
                    : _Fact(
                        'Siguiente',
                        formatDay(overdue ? upcoming : status['nextDueDate']),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(label.toUpperCase(), style: theme.labelSmall),
        Text(value, style: theme.titleSmall),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan});
  final Json plan;

  @override
  Widget build(BuildContext context) {
    final reminder = (plan['reminderDays'] as num?)?.toInt() ?? 0;
    return ListGroup(
      children: [
        _row(context, 'Monto', formatMoney(plan['amount'])),
        _row(context, 'Frecuencia', frequencyLabel(plan)),
        _row(context, 'Desde', formatDay(plan['startDate'])),
        _row(
          context,
          'Aviso',
          reminder == 0 ? 'El mismo día' : '$reminder días antes',
        ),
        _row(
          context,
          'Contacto',
          null,
          trailing: text(plan['contactPhone']).isEmpty
              ? Text(text(plan['contactName'], '—'))
              : contactLine(
                  [
                    if (text(plan['contactName']).isNotEmpty)
                      text(plan['contactName']),
                    text(plan['contactPhone']),
                  ].join(' · '),
                ),
        ),
        if (text(plan['notes']).isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                Text('Nota', style: Theme.of(context).textTheme.bodySmall),
                Text(text(plan['notes'])),
              ],
            ),
          ),
        if (plan['paused'] == true) _row(context, 'Estado', 'Pausado'),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String? value, {
    Widget? trailing,
  }) {
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        spacing: 12,
        children: [
          Text(
            label,
            style: theme.bodyMedium?.copyWith(color: AppColors.textMuted),
          ),
          const Spacer(),
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child:
                  trailing ??
                  Text(
                    value ?? '—',
                    textAlign: TextAlign.right,
                    style: theme.titleSmall,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({
    required this.payment,
    required this.plan,
    required this.onTap,
  });
  final Json payment;
  final Json plan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final voided = payment['voidedAt'] != null;
    final periods = (payment['periods'] as num?)?.toInt() ?? 1;
    final cover = BillingCalendar.fromPlan(plan)
        .coverLabel(text(payment['coversFrom']), periods);
    final method = methodLabel(payment['method']);
    final row = ListRow(
      title: formatMoney(payment['amount']),
      subtitle: [
        cover,
        if (method.isNotEmpty) method,
        'pagado ${formatDay(payment['paidAt'])}',
      ].join(' · '),
      trailing: voided
          ? const StatusBadge('Anulado', dot: false)
          : StatusBadge(periodsLabel(periods), tone: 'accent', dot: false),
      onTap: onTap,
    );
    return voided ? Opacity(opacity: 0.55, child: row) : row;
  }
}

// ------------------------------------------------------------------ hojas

class _PaymentDetail extends StatelessWidget {
  const _PaymentDetail({
    required this.payment,
    required this.plan,
    required this.onVoid,
  });
  final Json payment;
  final Json plan;
  final VoidCallback onVoid;

  @override
  Widget build(BuildContext context) {
    final voided = payment['voidedAt'] != null;
    final periods = (payment['periods'] as num?)?.toInt() ?? 1;
    final lines = <(String, String)>[
      (
        'Cubre',
        '${BillingCalendar.fromPlan(plan).coverLabel(text(payment['coversFrom']), periods)} (${periodsLabel(periods)})',
      ),
      ('Pagado el', formatDay(payment['paidAt'])),
      if (methodLabel(payment['method']).isNotEmpty)
        ('Método', methodLabel(payment['method'])),
      if (text(payment['reference']).isNotEmpty)
        ('Referencia', text(payment['reference'])),
      if (text(payment['note']).isNotEmpty) ('Nota', text(payment['note'])),
      if (text(payment['recordedBy']).isNotEmpty)
        ('Registrado por', text(payment['recordedBy'])),
      if (voided) ...[
        ('Anulado', formatDateTime(payment['voidedAt'])),
        if (text(payment['voidedBy']).isNotEmpty)
          ('Anulado por', text(payment['voidedBy'])),
        if (text(payment['voidReason']).isNotEmpty)
          ('Motivo', text(payment['voidReason'])),
      ],
    ];
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (label, value) in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                SizedBox(
                  width: 120,
                  child: Text(
                    label,
                    style: theme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                Expanded(child: Text(value)),
              ],
            ),
          ),
        if (!voided) ...[
          const SizedBox(height: 8),
          GhostButton(
            'Anular pago',
            danger: true,
            expand: true,
            onPressed: onVoid,
          ),
        ],
      ],
    );
  }
}

class _ReminderSheet extends StatefulWidget {
  const _ReminderSheet({
    required this.to,
    required this.message,
    required this.uri,
  });
  final String to;
  final String message;
  final Uri uri;

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Muted('Para ${widget.to}'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.08),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomRight: Radius.circular(18),
              bottomLeft: Radius.circular(6),
            ),
            border: Border.all(
              color: AppColors.success.withValues(alpha: 0.25),
            ),
          ),
          child: Text(widget.message, style: const TextStyle(height: 1.5)),
        ),
        const SizedBox(height: 8),
        const Muted('Puedes editarlo en WhatsApp antes de enviarlo.'),
        const SizedBox(height: 18),
        PrimaryButton(
          'Abrir WhatsApp',
          expand: true,
          icon: Icons.chat_rounded,
          onPressed: () async {
            final ok = await launchUrl(
              widget.uri,
              mode: LaunchMode.externalApplication,
            );
            if (!ok && context.mounted) {
              showToast(context, 'No se pudo abrir WhatsApp', error: true);
            }
          },
        ),
        const SizedBox(height: 10),
        GhostButton(
          _copied ? 'Copiado' : 'Copiar mensaje',
          expand: true,
          icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
          onPressed: () async {
            await copyText(widget.message);
            if (mounted) setState(() => _copied = true);
          },
        ),
      ],
    );
  }
}

/// Etiqueta de campo, igual que la de [LabeledField].
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: AppColors.neutral, fontSize: 12.5),
    ),
  );
}

Future<String?> _pickDate(BuildContext context, String initial) async {
  final init = parseYmd(initial) ?? DateTime.now();
  final picked = await showDatePicker(
    context: context,
    initialDate: DateTime(init.year, init.month, init.day),
    firstDate: DateTime(2020),
    lastDate: DateTime(2100),
  );
  return picked == null ? null : toYmd(picked);
}

String _amountText(num value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(2);

class _PlanForm extends StatefulWidget {
  const _PlanForm({
    required this.base,
    required this.app,
    required this.businessName,
    required this.plan,
    required this.suggestedPhone,
    required this.today,
    required this.focusPhone,
    required this.onSaved,
  });
  final String base;
  final String app;
  final String businessName;
  final Json? plan;
  final String? suggestedPhone;
  final String today;
  final bool focusPhone;
  final ValueChanged<Json> onSaved;

  @override
  State<_PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends State<_PlanForm> {
  late final Json? _plan = widget.plan;
  late final _amount = TextEditingController(
    text: _plan == null
        ? ''
        : _amountText(num.tryParse(text(_plan!['amount'])) ?? 0),
  );
  late final _contact = TextEditingController(
    text: text(_plan?['contactName']),
  );
  late final _phone = TextEditingController(
    text: text(_plan?['contactPhone'], widget.suggestedPhone ?? ''),
  );
  late final _notes = TextEditingController(text: text(_plan?['notes']));
  late bool _yearly = _plan?['frequency'] == 'yearly';
  late int _day = (_plan?['dueDay'] as num?)?.toInt() ?? 15;
  late int _reminder = (_plan?['reminderDays'] as num?)?.toInt() ?? 3;
  late bool _paused = _plan?['paused'] == true;
  late String? _start = _plan == null ? null : text(_plan!['startDate']);
  bool _saving = false;
  String _error = '';

  String get _startShown =>
      _start ??
      firstDueOnOrAfter(yearly: _yearly, dueDay: _day, from: widget.today);

  @override
  void dispose() {
    _amount.dispose();
    _contact.dispose();
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = num.tryParse(_amount.text.trim().replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Escribe el monto acordado');
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      final api = AppScope.of(context, listen: false).session.api;
      final navigator = Navigator.of(context);
      final result = await api.send(
        '${widget.base}/plan',
        method: 'PUT',
        body: {
          if (widget.app != 'absolute-pos') 'businessName': widget.businessName,
          'amount': amount,
          'frequency': _yearly ? 'yearly' : 'monthly',
          'dueDay': _day,
          'startDate': _startShown,
          'reminderDays': _reminder,
          'contactName': _contact.text.trim(),
          'contactPhone': _phone.text.trim(),
          'notes': _notes.text.trim(),
          'paused': _paused,
        },
      );
      navigator.pop();
      widget.onSaved(asJson(result));
      notifyBillingChanged();
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppPalette.of(context).accent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledField(
          label: 'Monto acordado (MXN)',
          controller: _amount,
          hint: '450',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          icon: Icons.attach_money_rounded,
        ),
        const _FieldLabel('Frecuencia'),
        SegmentedTabs<bool>(
          segments: const [Segment(false, 'Mensual'), Segment(true, 'Anual')],
          value: _yearly,
          onChanged: (v) => setState(() => _yearly = v),
        ),
        const SizedBox(height: 16),
        _FieldLabel(
          _yearly ? 'Día de pago (del mes de inicio)' : 'Día de pago',
        ),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          childAspectRatio: 1.1,
          children: [
            for (var d = 1; d <= 31; d++)
              Pressable(
                onTap: () => setState(() => _day = d),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: d == _day ? accent : AppColors.surfaceSunken,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: d == _day ? accent : AppColors.border,
                    ),
                  ),
                  child: Text(
                    '$d',
                    style: TextStyle(
                      color: d == _day
                          ? AppPalette.of(context).onAccent
                          : AppColors.textSecondary,
                      fontWeight: d == _day ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        const Muted('Si el mes es más corto, vence el último día.'),
        const SizedBox(height: 16),
        const _FieldLabel('Primer vencimiento'),
        GhostButton(
          formatDay(_startShown),
          expand: true,
          icon: Icons.event_rounded,
          onPressed: () async {
            final picked = await _pickDate(context, _startShown);
            if (picked != null) setState(() => _start = picked);
          },
        ),
        const SizedBox(height: 16),
        const _FieldLabel('Avisar antes del vencimiento'),
        SegmentedTabs<int>(
          segments: const [
            Segment(0, 'Mismo día'),
            Segment(3, '3 días'),
            Segment(5, '5 días'),
            Segment(7, '7 días'),
          ],
          value: _reminder,
          onChanged: (v) => setState(() => _reminder = v),
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Contacto',
          controller: _contact,
          hint: 'Nombre',
          icon: Icons.person_outline_rounded,
        ),
        LabeledField(
          label: widget.focusPhone
              ? 'WhatsApp (falta para el recordatorio)'
              : 'WhatsApp',
          controller: _phone,
          hint: '999 123 4567',
          keyboardType: TextInputType.phone,
          icon: Icons.chat_outlined,
        ),
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 16),
          child: Muted('10 dígitos: se agrega +52.'),
        ),
        LabeledField(
          label: 'Nota',
          controller: _notes,
          hint: 'Ej. paga por transferencia, pide recibo',
          maxLines: 3,
        ),
        if (_plan != null)
          SwitchListTile(
            contentPadding: const EdgeInsets.only(left: 4),
            title: const Text('Pausar seguimiento'),
            subtitle: const Text('No se calculan vencimientos'),
            value: _paused,
            activeThumbColor: accent,
            onChanged: (v) => setState(() => _paused = v),
          ),
        const SizedBox(height: 8),
        ErrorText(_error),
        PrimaryButton(
          'Guardar plan',
          expand: true,
          loading: _saving,
          onPressed: _save,
        ),
      ],
    );
  }
}

class _PaymentForm extends StatefulWidget {
  const _PaymentForm({
    required this.base,
    required this.plan,
    required this.account,
    required this.onSaved,
  });
  final String base;
  final Json plan;
  final Json account;
  final ValueChanged<Json> onSaved;

  @override
  State<_PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends State<_PaymentForm> {
  late final String _today = text(
    asJson(widget.account['status'])['today'],
    toYmd(DateTime.now()),
  );
  late final Json _suggested = asJson(widget.account['suggestedPayment']);
  late final List<String> _dues = payableDues(
    widget.plan,
    asList(widget.account['payments']),
    _today,
  );
  late final num _unit = num.tryParse(text(widget.plan['amount'])) ?? 0;
  late String _from = text(
    _suggested['coversFrom'],
    _dues.isEmpty ? _today : _dues.first,
  );
  late int _periods = (_suggested['periods'] as num?)?.toInt() ?? 1;
  late final _amount = TextEditingController(
    text: _amountText(_unit * _periods),
  );
  final _reference = TextEditingController();
  final _note = TextEditingController();
  bool _amountEdited = false;
  String _paidAt = '';
  String _when = 'today';
  String _method = 'transfer';
  bool _saving = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _paidAt = _today;
  }

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  void _setPeriods(int n) {
    setState(() {
      _periods = n.clamp(1, 24);
      if (!_amountEdited) _amount.text = _amountText(_unit * _periods);
    });
  }

  Future<void> _save() async {
    final amount = num.tryParse(_amount.text.trim().replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Escribe el monto pagado');
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      final api = AppScope.of(context, listen: false).session.api;
      final navigator = Navigator.of(context);
      final result = await api.send(
        '${widget.base}/payments',
        method: 'POST',
        body: {
          'amount': amount,
          'paidAt': _paidAt,
          'coversFrom': _from,
          'periods': _periods,
          'method': _method,
          if (_reference.text.trim().isNotEmpty)
            'reference': _reference.text.trim(),
          if (_note.text.trim().isNotEmpty) 'note': _note.text.trim(),
        },
      );
      navigator.pop();
      widget.onSaved(asJson(result));
      notifyBillingChanged();
      if (mounted) showToast(context, 'Pago registrado');
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cal = BillingCalendar.fromPlan(widget.plan);
    final typed = num.tryParse(_amount.text.trim().replaceAll(',', ''));
    final expected = _unit * _periods;
    final options = {..._dues, _from}.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _FieldLabel('Desde el periodo'),
        DropdownButtonFormField<String>(
          initialValue: _from,
          isExpanded: true,
          items: [
            for (final due in options)
              DropdownMenuItem(
                value: due,
                child: Text(
                  due.compareTo(_today) < 0
                      ? '${formatDay(due)} · vencido'
                      : formatDay(due),
                ),
              ),
          ],
          onChanged: (v) => setState(() => _from = v ?? _from),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _FieldLabel('Periodos que cubre'),
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text('Cubre: ${cal.coverLabel(_from, _periods)}'),
                  ),
                ],
              ),
            ),
            _Stepper(
              value: _periods,
              onMinus: _periods > 1 ? () => _setPeriods(_periods - 1) : null,
              onPlus: _periods < 24 ? () => _setPeriods(_periods + 1) : null,
            ),
          ],
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Monto pagado (MXN)',
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          icon: Icons.attach_money_rounded,
          onChanged: (_) => setState(() => _amountEdited = true),
        ),
        if (typed != null && typed != expected)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 16),
            child: Text(
              'Distinto al acordado (${formatMoney(expected)})',
              style: const TextStyle(color: AppColors.warning, fontSize: 12.5),
            ),
          ),
        const _FieldLabel('Fecha de pago'),
        SegmentedTabs<String>(
          segments: [
            const Segment('today', 'Hoy'),
            const Segment('yesterday', 'Ayer'),
            Segment('other', _when == 'other' ? formatDay(_paidAt) : 'Otra…'),
          ],
          value: _when,
          onChanged: (v) async {
            if (v == 'other') {
              final picked = await _pickDate(context, _paidAt);
              if (picked == null) return;
              setState(() {
                _when = 'other';
                _paidAt = picked;
              });
              return;
            }
            final today = parseYmd(_today)!;
            setState(() {
              _when = v;
              _paidAt = v == 'today'
                  ? _today
                  : toYmd(today.subtract(const Duration(days: 1)));
            });
          },
        ),
        const SizedBox(height: 16),
        const _FieldLabel('Método'),
        SegmentedTabs<String>(
          segments: const [
            Segment('transfer', 'Transf.'),
            Segment('cash', 'Efectivo'),
            Segment('card', 'Tarjeta'),
            Segment('other', 'Otro'),
          ],
          value: _method,
          onChanged: (v) => setState(() => _method = v),
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Referencia (opcional)',
          controller: _reference,
          hint: 'SPEI, folio…',
        ),
        LabeledField(
          label: 'Nota (opcional)',
          controller: _note,
          hint: 'Ej. pagó 3 meses por adelantado',
          maxLines: 2,
        ),
        ErrorText(_error),
        PrimaryButton(
          'Guardar pago',
          expand: true,
          loading: _saving,
          onPressed: _save,
        ),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, this.onMinus, this.onPlus});
  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, String label, VoidCallback? onTap) =>
        IconButton(
          tooltip: label,
          onPressed: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap();
                },
          icon: Icon(icon, size: 20),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surfaceRaised,
            foregroundColor: AppColors.text,
            minimumSize: const Size(44, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(Icons.remove_rounded, 'Menos periodos', onMinus),
          SizedBox(
            width: 36,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          button(Icons.add_rounded, 'Más periodos', onPlus),
        ],
      ),
    );
  }
}
