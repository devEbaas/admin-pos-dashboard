import 'package:flutter/material.dart';

import '../app_model.dart';
import '../billing.dart';
import '../format.dart';
import '../screens/login.dart';
import '../theme/app_theme.dart';
import 'badges.dart';
import 'cards.dart';
import 'pressable.dart';

/// Tarjeta "Pagos" del detalle de un negocio. Carga su propia cuenta y, si
/// falla, se queda en una línea discreta: nunca rompe el detalle.
class BillingSummaryCard extends StatefulWidget {
  const BillingSummaryCard({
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
  State<BillingSummaryCard> createState() => _BillingSummaryCardState();
}

class _BillingSummaryCardState extends State<BillingSummaryCard> {
  Json? _account;
  bool _failed = false;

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
    try {
      final api = AppScope.of(context, listen: false).session.api;
      final data = await api.get(
        '/admin/billing/accounts/${widget.app}/${Uri.encodeComponent(widget.businessId)}',
      );
      if (mounted) {
        setState(() {
          _account = asJson(data);
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final account = _account;
    final status = asJson(account?['status']);
    final plan = account?['plan'] == null ? null : asJson(account!['plan']);
    final tone = billingStatusTone(status);
    final color = switch (tone) {
      'danger' => AppColors.danger,
      'warning' => AppColors.warning,
      'success' => AppColors.success,
      _ => AppColors.textMuted,
    };

    final String subtitle;
    if (_failed) {
      subtitle = 'Pagos no disponibles';
    } else if (account == null) {
      subtitle = 'Cargando…';
    } else if (plan == null) {
      subtitle = 'Sin plan · opcional';
    } else if (status['status'] == 'overdue') {
      subtitle =
          'Vencido desde ${formatDay(status['nextDueDate'])} · ${formatMoney(status['amountDue'], currency: false)}';
    } else if (status['status'] == 'paused') {
      subtitle = 'Seguimiento pausado';
    } else {
      subtitle =
          'Próximo pago ${formatDay(status['nextDueDate'])} · ${formatMoney(plan['amount'], currency: false)}';
    }

    return Pressable(
      onTap: () => AppScope.of(context, listen: false).push(
        Place(
          'billing',
          id: widget.businessId,
          app: widget.app,
          title: widget.businessName,
          phone: widget.suggestedPhone,
        ),
      ),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(Icons.payments_outlined, color: color, size: 21),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Text('Pagos', style: theme.titleSmall),
                      if (account != null && plan != null)
                        StatusBadge(billingStatusLabel(status), tone: tone),
                    ],
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.bodySmall?.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
