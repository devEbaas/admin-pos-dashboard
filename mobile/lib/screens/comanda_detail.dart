import 'package:flutter/material.dart';

import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'login.dart';

class ComandaDetailScreen extends StatefulWidget {
  const ComandaDetailScreen({super.key, required this.id});
  final String id;

  @override
  State<ComandaDetailScreen> createState() => _ComandaDetailScreenState();
}

class _ComandaDetailScreenState extends State<ComandaDetailScreen> {
  Json? _business;
  List<Json> _codes = [];
  String _error = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final api = AppScope.of(context, listen: false).session.api;
      final results = await Future.wait([
        api.get('/admin/comanda/businesses/${widget.id}'),
        api.get('/admin/comanda/businesses/${widget.id}/pairing-codes'),
      ]);
      if (!mounted) return;
      setState(() {
        _business = asJson(results[0]);
        _codes = asList(results[1]);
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

  Json? get _active {
    for (final caja in asList(_business?['cajas'])) {
      if (caja['revokedAt'] == null) return caja;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _business == null) return const Loading();
    if (_business == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: ErrorText(_error, onRetry: _load),
      );
    }
    final business = _business!;
    final active = _active;
    final cajas = asList(business['cajas']);
    final theme = Theme.of(context).textTheme;
    return PageScroll(
      onRefresh: _load,
      header: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text(business['name']), style: theme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              '${shortId(business['id'])} · alta ${formatDateTime(business['createdAt'])}',
              style: monoStyle(context, size: 12.5, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
      children: [
        BillingSummaryCard(
          app: 'absolute-comanda',
          businessId: text(business['id'], widget.id),
          businessName: text(business['name']),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          active == null
              ? 'Generar código de emparejamiento'
              : 'Generar código para otra caja',
          expand: true,
          icon: Icons.qr_code_rounded,
          onPressed: () => _pair(context, business),
        ),
        const SizedBox(height: 12),
        ErrorText(_error),
        const SectionLabel('Caja activa'),
        if (active == null)
          const EmptyText(
            'Todavía no hay caja emparejada.',
            icon: Icons.point_of_sale_rounded,
          )
        else
          Reveal(
            child: AppCard(
              tinted: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      Icon(
                        Icons.point_of_sale_rounded,
                        color: AppPalette.of(context).accent,
                      ),
                      Expanded(
                        child: Text(
                          text(active['name']),
                          style: theme.titleMedium,
                        ),
                      ),
                      active['connected'] == true
                          ? const StatusBadge('En línea', tone: 'success')
                          : const StatusBadge('Sin conexión'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Muted(
                    [
                      if (text(active['appVersion']).isNotEmpty)
                        text(active['appVersion']),
                      if (active['connected'] != true)
                        'Última conexión ${relativeTime(active['lastSeenAt'])}',
                    ].join(' · '),
                  ),
                  const SizedBox(height: 14),
                  GhostButton(
                    'Revocar caja',
                    danger: true,
                    expand: true,
                    onPressed: () => _revoke(context, active),
                  ),
                ],
              ),
            ),
          ),
        const SectionLabel('Cajas'),
        if (cajas.isEmpty) const EmptyText('Sin cajas.'),
        if (cajas.isNotEmpty)
          ListGroup(
            children: [
              for (final caja in cajas)
                ListRow(
                  icon: Icons.point_of_sale_outlined,
                  title: text(caja['name']),
                  subtitle: 'Alta ${formatDateTime(caja['createdAt'])}',
                  trailing: StatusBadge(
                    caja['revokedAt'] == null ? 'Activa' : 'Revocada',
                    tone: caja['revokedAt'] == null ? 'success' : 'danger',
                  ),
                ),
            ],
          ),
        const SectionLabel('Códigos'),
        if (_codes.isEmpty)
          const EmptyText(
            'Todavía no hay códigos.',
            icon: Icons.qr_code_2_rounded,
          ),
        if (_codes.isNotEmpty)
          ListGroup(
            children: [for (final code in _codes) _codeRow(code, cajas)],
          ),
      ],
    );
  }

  Widget _codeRow(Json code, List<Json> cajas) {
    final status = text(code['status']);
    final label = switch (status) {
      'active' => 'Activo',
      'used' => 'Usado',
      'expired' => 'Expirado',
      'invalidated' => 'Anulado',
      _ => status,
    };
    final tone = switch (status) {
      'active' => 'success',
      'used' => 'accent',
      'invalidated' => 'danger',
      _ => 'neutral',
    };
    String cajaName = '';
    for (final caja in cajas) {
      if (caja['id'] == code['cajaId']) cajaName = text(caja['name']);
    }
    return ListRow(
      title: cajaName.isEmpty
          ? 'Creado ${formatDateTime(code['createdAt'])}'
          : cajaName,
      subtitle: [
        if (cajaName.isNotEmpty) 'Creado ${formatDateTime(code['createdAt'])}',
        'Vence ${formatDateTime(code['expiresAt'])}',
      ].join(' · '),
      trailing: StatusBadge(label, tone: tone),
    );
  }

  Future<void> _revoke(BuildContext context, Json caja) async {
    final ok = await confirm(
      context,
      '¿Revocar la caja "${text(caja['name'])}"? Se desconecta de inmediato y sus comanderas dejan de funcionar hasta que emparejes una caja nueva.',
    );
    if (!ok || !context.mounted) return;
    try {
      final api = AppScope.of(context, listen: false).session.api;
      await api.send(
        '/admin/comanda/cajas/${caja['id']}/revoke',
        method: 'POST',
      );
      await _load();
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    }
  }

  Future<void> _pair(BuildContext context, Json business) async {
    await showSheet(
      context,
      title: 'Código de emparejamiento',
      child: _PairForm(businessId: text(business['id']), onDone: _load),
    );
  }
}

class _PairForm extends StatefulWidget {
  const _PairForm({required this.businessId, required this.onDone});
  final String businessId;
  final Future<void> Function() onDone;

  @override
  State<_PairForm> createState() => _PairFormState();
}

class _PairFormState extends State<_PairForm> {
  int _minutes = 15;
  Json? _current;
  bool _saving = false;
  String _error = '';
  bool _copied = false;

  Future<void> _generate() async {
    setState(() {
      _saving = true;
      _error = '';
      _copied = false;
    });
    try {
      final api = AppScope.of(context, listen: false).session.api;
      final result = asJson(
        await api.send(
          '/admin/comanda/businesses/${widget.businessId}/pairing-codes',
          method: 'POST',
          body: {'minutes': _minutes},
        ),
      );
      if (!mounted) return;
      setState(() => _current = result);
      await widget.onDone();
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = text(_current?['code']);
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Vigencia',
            style: theme.labelMedium?.copyWith(
              color: AppColors.neutral,
              fontSize: 12.5,
            ),
          ),
        ),
        SegmentedTabs<int>(
          segments: const [
            Segment(15, '15 min'),
            Segment(60, '1 h'),
            Segment(240, '4 h'),
            Segment(1440, '24 h'),
          ],
          value: _minutes,
          onChanged: (value) => setState(() => _minutes = value),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          _saving ? 'Generando...' : 'Generar',
          expand: true,
          loading: _saving,
          onPressed: _generate,
        ),
        const SizedBox(height: 12),
        ErrorText(_error),
        if (code.isNotEmpty)
          Reveal(
            child: AppCard(
              tinted: true,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Text('CÓDIGO DE CAJA', style: theme.labelSmall),
                  const SizedBox(height: 8),
                  SelectableText(
                    code,
                    style: monoStyle(
                      context,
                      size: 30,
                      color: AppColors.text,
                    ).copyWith(letterSpacing: 4, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Vence en ',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      CountdownText(
                        DateTime.tryParse(text(_current?['expiresAt'])),
                        style: monoStyle(
                          context,
                          size: 13,
                          color: AppColors.text,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GhostButton(
                    _copied ? 'Copiado' : 'Copiar',
                    expand: true,
                    icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
                    onPressed: () async {
                      await copyText(code);
                      if (mounted) setState(() => _copied = true);
                    },
                  ),
                  const SizedBox(height: 10),
                  const Muted(
                    'Si cierras esta hoja sin copiarlo, hay que generar otro.',
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
