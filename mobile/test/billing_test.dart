import 'package:admin_pos_mobile/billing.dart';
import 'package:admin_pos_mobile/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const plan = {
    'businessName': 'Café La Esquina',
    'amount': '450.00',
    'frequency': 'monthly',
    'dueDay': 15,
    'startDate': '2026-09-15',
    'contactName': 'Luis',
    'contactPhone': '999 123 4567',
  };

  test('formatMoney con miles y decimales', () {
    expect(formatMoney('1350'), '\$1,350.00 MXN');
    expect(formatMoney(450.5, currency: false), '\$450.50');
    expect(formatMoney('1234567.891'), '\$1,234,567.89 MXN');
    expect(formatMoney(null), '—');
  });

  test('fechas sin hora', () {
    expect(formatDay('2027-01-15'), '15 ene 2027');
    expect(formatDayLong('2026-12-15'), '15 de diciembre de 2026');
    expect(formatMonth('2026-12-15'), 'dic 2026');
    expect(formatDay(null), '—');
  });

  test('whatsappNumber agrega 52 a 10 dígitos', () {
    expect(whatsappNumber('999 123 4567'), '529991234567');
    expect(whatsappNumber('+1 555 123 4567'), '15551234567');
    expect(whatsappNumber('12345'), isNull);
  });

  test('calendario: día 31 se recorta y no se corre', () {
    final cal = BillingCalendar(
      yearly: false,
      dueDay: 31,
      startDate: '2027-01-01',
    );
    expect(cal.dueAt(0), '2027-01-31');
    expect(cal.dueAt(1), '2027-02-28');
    expect(cal.dueAt(2), '2027-03-31');
    expect(cal.dueAt(3), '2027-04-30');
  });

  test('calendario anual y etiqueta de cobertura', () {
    final cal = BillingCalendar.fromPlan(plan);
    expect(cal.coverLabel('2026-12-15', 1), 'dic 2026');
    expect(cal.coverLabel('2026-12-15', 3), 'dic 2026 – feb 2027');
    final yearly = BillingCalendar(
      yearly: true,
      dueDay: 10,
      startDate: '2026-03-11',
    );
    expect(yearly.dueAt(0), '2027-03-10');
    expect(yearly.coverLabel('2027-03-10', 2), '2027 – 2028');
  });

  test('payableDues omite lo ya pagado', () {
    final dues = payableDues(
      plan,
      [
        {'coversFrom': '2026-09-15', 'coversUntil': '2026-12-15'},
        {
          'coversFrom': '2026-12-15',
          'coversUntil': '2027-01-15',
          'voidedAt': '2026-12-17T10:00:00Z',
        },
      ],
      '2026-12-18',
      ahead: 2,
    );
    expect(dues, ['2026-12-15', '2027-01-15', '2027-02-15']);
  });

  test(
    'mensaje de vencido y de próximo pago, firmado por Absolute Systems',
    () {
      final overdue = buildReminderMessage(
        plan: plan,
        status: {
          'status': 'overdue',
          'overduePeriods': 1,
          'amountDue': '450.00',
          'nextDueDate': '2026-12-15',
        },
        appName: 'Absolute POS',
      );
      expect(overdue, contains('Hola Luis, te saludamos de Absolute Systems.'));
      expect(
        overdue,
        contains('*Café La Esquina*: 1 periodo por *\$450.00 MXN*'),
      );
      expect(overdue, contains('desde el 15 de diciembre de 2026'));

      final soon = buildReminderMessage(
        plan: {...plan, 'contactName': null},
        status: {
          'status': 'due_soon',
          'nextDueDate': '2027-01-15',
          'upcomingDueDate': '2027-01-15',
        },
        appName: 'Absolute POS',
      );
      expect(soon, startsWith('Hola, te saludamos de Absolute Systems.'));
      expect(soon, contains('vence el 15 de enero de 2027'));
    },
  );

  test('wa.me codifica saltos de línea y acentos', () {
    final uri = whatsappUri('999 123 4567', 'Hola\nCafé');
    expect(uri.toString(), 'https://wa.me/529991234567?text=Hola%0ACaf%C3%A9');
    expect(whatsappUri('', 'x'), isNull);
  });

  test('etiquetas de estado', () {
    expect(
      billingStatusLabel({'status': 'overdue', 'overduePeriods': 2}),
      'Vencido · 2',
    );
    expect(
      billingStatusLabel({'status': 'due_soon', 'daysUntilDue': 0}),
      'Vence hoy',
    );
    expect(billingStatusTone({'status': 'due_soon'}), 'warning');
    expect(frequencyLabel(plan), 'Mensual · cada día 15');
  });
}
