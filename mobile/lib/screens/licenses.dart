import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'login.dart';

class LicenseRequestsScreen extends StatefulWidget {
  const LicenseRequestsScreen({super.key});

  @override
  State<LicenseRequestsScreen> createState() => _LicenseRequestsScreenState();
}

class _LicenseRequestsScreenState extends State<LicenseRequestsScreen> {
  List<Json> _items = [];
  bool _showAll = false;
  bool _loading = true;
  String _error = '';
  String? _acting;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final query = _showAll ? '' : '?status=pending';
      final data = await AppScope.of(
        context,
        listen: false,
      ).session.api.get('/admin/license-requests$query');
      if (!mounted) return;
      setState(() {
        _items = asList(data);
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

  @override
  Widget build(BuildContext context) {
    return PageScroll(
      onRefresh: _load,
      children: [
        SectionLabel(
          _showAll ? 'Todas las solicitudes' : 'Pendientes',
          trailing: _FilterButton(
            showAll: _showAll,
            onToggle: () {
              _showAll = !_showAll;
              _load();
            },
          ),
        ),
        const Muted(
          'Activaciones pedidas desde instalaciones (escritorio o móvil) ya emparejadas.',
        ),
        const SizedBox(height: 14),
        ErrorText(_error, onRetry: _load),
        if (_loading) const Loading(),
        if (!_loading && _items.isEmpty)
          EmptyText(
            _showAll
                ? 'Todavía no hay solicitudes de licencia.'
                : 'No hay solicitudes pendientes.',
            icon: Icons.task_alt_rounded,
          ),
        for (final (i, row) in _items.indexed)
          Reveal(index: i, child: _card(row)),
      ],
    );
  }

  Widget _card(Json row) {
    final device = asJson(row['device']);
    final business = asJson(device['business']);
    final status = text(row['status'], 'pending');
    final label = switch (status) {
      'active' => 'Activa',
      'revoked' => 'Revocada',
      _ => 'Pendiente',
    };
    final tone = switch (status) {
      'active' => 'success',
      'revoked' => 'danger',
      _ => 'accent',
    };
    final acting = _acting == row['id'];
    final mobile = device['platform'] == 'mobile';
    return LicenseCard(
      title: text(business['name']),
      subtitle: '${mobile ? 'Móvil' : 'Escritorio'} · ${text(device['label'])}',
      time: relativeTime(row['requestedAt']),
      badge: StatusBadge(label, tone: tone),
      actions: [
        if (status == 'pending')
          Expanded(
            child: PrimaryButton(
              acting ? 'Activando...' : 'Activar',
              expand: true,
              loading: acting,
              onPressed: () => _act(row, 'approve'),
            ),
          ),
        if (status == 'active')
          Expanded(
            child: GhostButton(
              acting ? 'Revocando...' : 'Revocar',
              expand: true,
              danger: true,
              loading: acting,
              onPressed: () => _act(row, 'revoke'),
            ),
          ),
      ],
    );
  }

  Future<void> _act(Json row, String action) async {
    if (action == 'revoke') {
      final ok = await confirm(
        context,
        '¿Revocar la licencia de "${text(asJson(row['device'])['label'])}"?',
      );
      if (!ok || !mounted) return;
    }
    setState(() => _acting = text(row['id']));
    try {
      final api = AppScope.of(context, listen: false).session.api;
      await api.send(
        '/admin/license-requests/${row['id']}/$action',
        method: 'POST',
      );
      if (mounted) {
        showToast(
          context,
          action == 'approve' ? 'Licencia activada' : 'Licencia revocada',
        );
      }
      await _load();
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _acting = null);
    }
  }
}

class OfflineLicensesScreen extends StatefulWidget {
  const OfflineLicensesScreen({super.key});

  @override
  State<OfflineLicensesScreen> createState() => _OfflineLicensesScreenState();
}

class _OfflineLicensesScreenState extends State<OfflineLicensesScreen> {
  List<Json> _items = [];
  bool _showAll = false;
  bool _loading = true;
  String _error = '';
  String? _acting;
  String? _copied;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final slug = AppScope.of(context, listen: false).appSlug ?? 'absolute-pos';
    setState(() => _loading = true);
    try {
      final params = <String, String>{'app': slug};
      if (!_showAll) params['status'] = 'pending';
      final query = Uri(queryParameters: params).query;
      final data = await AppScope.of(
        context,
        listen: false,
      ).session.api.get('/admin/offline-license-requests?$query');
      if (!mounted) return;
      setState(() {
        _items = asList(data);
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

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context).currentApp;
    return PageScroll(
      onRefresh: _load,
      children: [
        SectionLabel(
          _showAll ? 'Todas las solicitudes' : 'Pendientes',
          trailing: _FilterButton(
            showAll: _showAll,
            onToggle: () {
              _showAll = !_showAll;
              _load();
            },
          ),
        ),
        Muted(
          'Activaciones pedidas desde instalaciones de ${text(app?['name'], 'esta app')} sin emparejar (fingerprint de hardware).',
        ),
        const SizedBox(height: 14),
        ErrorText(_error, onRetry: _load),
        if (_loading) const Loading(),
        if (!_loading && _items.isEmpty)
          EmptyText(
            _showAll
                ? 'Todavía no hay solicitudes.'
                : 'No hay solicitudes pendientes.',
            icon: Icons.task_alt_rounded,
          ),
        for (final (i, row) in _items.indexed)
          Reveal(index: i, child: _card(row)),
      ],
    );
  }

  Widget _card(Json row) {
    final status = text(row['status'], 'pending');
    final label = switch (status) {
      'approved' => 'Aprobada',
      'rejected' => 'Rechazada',
      _ => 'Pendiente',
    };
    final tone = switch (status) {
      'approved' => 'success',
      'rejected' => 'danger',
      _ => 'accent',
    };
    final key = text(row['licenseKey']);
    final acting = _acting == row['id'];
    return LicenseCard(
      title: text(row['businessName'], text(row['contactName'], '—')),
      time: relativeTime(row['requestedAt']),
      badge: StatusBadge(label, tone: tone),
      code: text(row['hardwareId']),
      licenseKey: key.isEmpty ? null : key,
      copied: _copied == row['id'],
      onCopyKey: () async {
        await copyText(key);
        if (mounted) setState(() => _copied = text(row['id']));
      },
      actions: [
        if (status == 'pending') ...[
          Expanded(
            child: GhostButton(
              'Rechazar',
              expand: true,
              onPressed: acting ? null : () => _reject(row),
            ),
          ),
          Expanded(
            child: PrimaryButton(
              acting ? 'Activando...' : 'Activar',
              expand: true,
              loading: acting,
              onPressed: () => _approve(row),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _approve(Json row) async {
    setState(() => _acting = text(row['id']));
    try {
      final api = AppScope.of(context, listen: false).session.api;
      await api.send(
        '/admin/offline-license-requests/${row['id']}/approve',
        method: 'POST',
      );
      if (mounted) showToast(context, 'Licencia activada');
      await _load();
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _acting = null);
    }
  }

  Future<void> _reject(Json row) async {
    final ok = await confirm(
      context,
      '¿Rechazar la solicitud de "${text(row['hardwareId'])}"?',
    );
    if (!ok || !mounted) return;
    setState(() => _acting = text(row['id']));
    try {
      final api = AppScope.of(context, listen: false).session.api;
      await api.send(
        '/admin/offline-license-requests/${row['id']}/reject',
        method: 'POST',
      );
      await _load();
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _acting = null);
    }
  }
}

class GenerateKeyScreen extends StatefulWidget {
  const GenerateKeyScreen({super.key});

  @override
  State<GenerateKeyScreen> createState() => _GenerateKeyScreenState();
}

class _GenerateKeyScreenState extends State<GenerateKeyScreen> {
  final _hardware = TextEditingController();
  String _key = '';
  String _error = '';
  bool _saving = false;
  bool _copied = false;

  @override
  void dispose() {
    _hardware.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final hardwareId = _hardware.text.trim();
    if (hardwareId.isEmpty) return;
    final slug = AppScope.of(context, listen: false).appSlug ?? 'absolute-pos';
    setState(() {
      _saving = true;
      _error = '';
      _key = '';
      _copied = false;
    });
    try {
      final body = <String, String>{'hardwareId': hardwareId};
      if (slug != 'absolute-pos') body['app'] = slug;
      final api = AppScope.of(context, listen: false).session.api;
      final result = asJson(
        await api.send(
          '/admin/license-requests/generate-key',
          method: 'POST',
          body: body,
        ),
      );
      if (!mounted) return;
      setState(() => _key = text(result['licenseKey']));
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context).currentApp;
    final palette = AppPalette.of(context);
    final insets = MediaQuery.paddingOf(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 16, 20, insets.bottom + 28),
      children: [
        Muted(
          'Para instalaciones de ${text(app?['name'], 'esta app')} offline puro (sin pairing): pega el hardware ID '
          'que muestra la pantalla de licencia del cliente y genera su clave.',
        ),
        const SizedBox(height: 20),
        LabeledField(
          label: 'Hardware ID',
          controller: _hardware,
          icon: Icons.memory_rounded,
          mono: true,
          onChanged: (_) => setState(() {}),
          suffix: IconButton(
            tooltip: 'Pegar',
            icon: const Icon(Icons.content_paste_rounded, size: 20),
            onPressed: () async {
              final data = await Clipboard.getData(Clipboard.kTextPlain);
              final value = data?.text?.trim() ?? '';
              if (value.isNotEmpty) setState(() => _hardware.text = value);
            },
          ),
        ),
        ErrorText(_error),
        PrimaryButton(
          _saving ? 'Generando...' : 'Generar clave',
          expand: true,
          loading: _saving,
          icon: Icons.vpn_key_rounded,
          onPressed: _hardware.text.trim().isEmpty ? null : _generate,
        ),
        AnimatedSwitcher(
          duration: Motion.of(context, Motion.enter),
          switchInCurve: Motion.spring,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween(begin: 0.95, end: 1.0).animate(animation),
              child: child,
            ),
          ),
          child: _key.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  key: ValueKey(_key),
                  padding: const EdgeInsets.only(top: 20),
                  child: AppCard(
                    tinted: true,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          spacing: 8,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: AppColors.success,
                            ),
                            Text(
                              'CLAVE DE LICENCIA',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SelectableText(
                          _key,
                          style: monoStyle(
                            context,
                            size: 18,
                            color: palette.accent,
                          ).copyWith(fontWeight: FontWeight.w600, height: 1.5),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'HW · ${_hardware.text.trim()}',
                          style: monoStyle(
                            context,
                            size: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        GhostButton(
                          _copied ? 'Copiado' : 'Copiar',
                          expand: true,
                          icon: _copied
                              ? Icons.check_rounded
                              : Icons.copy_rounded,
                          onPressed: () async {
                            await copyText(_key);
                            if (mounted) setState(() => _copied = true);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// "Ver todas" / "Ver solo pendientes".
class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.showAll, required this.onToggle});
  final bool showAll;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return GhostButton(
      showAll ? 'Ver solo pendientes' : 'Ver todas',
      compact: true,
      icon: showAll ? Icons.filter_alt_rounded : Icons.filter_alt_off_rounded,
      onPressed: onToggle,
    );
  }
}

/// Tarjeta de una solicitud de licencia.
class LicenseCard extends StatelessWidget {
  const LicenseCard({
    super.key,
    required this.title,
    required this.time,
    required this.badge,
    this.subtitle,
    this.code,
    this.licenseKey,
    this.copied = false,
    this.onCopyKey,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final String time;
  final Widget badge;

  /// Hardware ID, en monoespacio.
  final String? code;
  final String? licenseKey;
  final bool copied;
  final VoidCallback? onCopyKey;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.titleSmall?.copyWith(fontSize: 15.5),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: theme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                    ],
                    const SizedBox(height: 3),
                    Text(time, style: theme.bodySmall),
                  ],
                ),
              ),
              badge,
            ],
          ),
          if (code != null && code!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceSunken,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: AppColors.border),
              ),
              child: SelectableText(
                'HW · $code',
                style: monoStyle(context, size: 12.5),
              ),
            ),
          ],
          if (licenseKey != null) ...[
            const SizedBox(height: 10),
            Pressable(
              onTap: onCopyKey,
              semanticLabel: 'Copiar clave',
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.28),
                  ),
                ),
                child: Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: Text(
                        copied ? 'Copiada' : licenseKey!,
                        style: monoStyle(
                          context,
                          size: 13,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                    Icon(
                      copied ? Icons.check_rounded : Icons.copy_rounded,
                      size: 18,
                      color: AppColors.success,
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(spacing: 10, children: actions),
          ],
        ],
      ),
    );
  }
}
