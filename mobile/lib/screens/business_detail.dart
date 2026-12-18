import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'login.dart';

class BusinessDetailScreen extends StatefulWidget {
  const BusinessDetailScreen({super.key, required this.id});
  final String id;

  @override
  State<BusinessDetailScreen> createState() => _BusinessDetailScreenState();
}

class _BusinessDetailScreenState extends State<BusinessDetailScreen> {
  Json? _business;
  List<Json> _devices = [];
  List<Json> _codes = [];
  List<Json> _users = [];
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
      final id = widget.id;
      final results = await Future.wait([
        api.get('/admin/businesses/$id'),
        api.get('/admin/businesses/$id/devices'),
        api.get('/admin/businesses/$id/devices/pairing-codes'),
        api.get('/admin/businesses/$id/users'),
      ]);
      if (!mounted) return;
      setState(() {
        _business = asJson(results[0]);
        _devices = asList(results[1]);
        _codes = asList(results[2]);
        _users = asList(results[3]);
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

  /// Teléfono del primer admin: prellena el WhatsApp del plan de pago.
  String? get _adminPhone {
    for (final user in _users) {
      final phone = text(user['phone']);
      if (user['role'] == 'admin' && phone.isNotEmpty) return phone;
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
    return DefaultTabController(
      length: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text(business['name']),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  '/${text(business['slug'])} · ${shortId(business['id'])}',
                  style: monoStyle(
                    context,
                    size: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 14),
                BillingSummaryCard(
                  app: 'absolute-pos',
                  businessId: widget.id,
                  businessName: text(business['name']),
                  suggestedPhone: _adminPhone,
                ),
                const SizedBox(height: 8),
                ErrorText(_error),
              ],
            ),
          ),
          const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            padding: EdgeInsets.symmetric(horizontal: 8),
            tabs: [
              Tab(text: 'Códigos'),
              Tab(text: 'Usuarios'),
              Tab(text: 'Licencias'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _PairingTab(
                  business: business,
                  codes: _codes,
                  onChanged: _load,
                ),
                _UsersTab(
                  businessId: widget.id,
                  users: _users,
                  onChanged: _load,
                ),
                _LicensesTab(
                  businessId: widget.id,
                  devices: _devices,
                  onChanged: _load,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PairingTab extends StatefulWidget {
  const _PairingTab({
    required this.business,
    required this.codes,
    required this.onChanged,
  });
  final Json business;
  final List<Json> codes;
  final Future<void> Function() onChanged;

  @override
  State<_PairingTab> createState() => _PairingTabState();
}

class _PairingTabState extends State<_PairingTab> {
  String _type = 'desktop';
  Json? _current;
  String _error = '';
  bool _saving = false;

  Future<void> _generate() async {
    setState(() => _saving = true);
    try {
      final api = AppScope.of(context, listen: false).session.api;
      final result = asJson(
        await api.send(
          '/admin/businesses/${widget.business['id']}/devices/pairing-codes',
          method: 'POST',
          body: {'deviceType': _type},
        ),
      );
      if (!mounted) return;
      setState(() {
        _current = result;
        _error = '';
      });
      await widget.onChanged();
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final slug = text(widget.business['slug']);
    final code = text(_current?['code']);
    final uri = code.isEmpty
        ? ''
        : Uri(
            scheme: 'absolutepos',
            host: 'pair',
            queryParameters: {'slug': slug, 'code': code},
          ).toString();
    return PageScroll(
      onRefresh: widget.onChanged,
      children: [
        const SizedBox(height: 8),
        SegmentedTabs<String>(
          segments: const [
            Segment('desktop', 'Escritorio'),
            Segment('mobile', 'Móvil'),
          ],
          value: _type,
          onChanged: (value) => setState(() => _type = value),
        ),
        const SizedBox(height: 8),
        const Muted(
          'El tipo lo elige quien genera el código, no el dispositivo.',
        ),
        const SizedBox(height: 14),
        PrimaryButton(
          _saving ? 'Generando...' : 'Generar código',
          expand: true,
          loading: _saving,
          icon: Icons.qr_code_rounded,
          onPressed: _generate,
        ),
        const SizedBox(height: 12),
        ErrorText(_error),
        AnimatedSwitcher(
          duration: Motion.of(context, Motion.enter),
          switchInCurve: Motion.spring,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween(begin: 0.96, end: 1.0).animate(animation),
              child: child,
            ),
          ),
          child: code.isEmpty
              ? const SizedBox.shrink()
              : PairingCodeCard(
                  key: ValueKey(code),
                  code: code,
                  qrData: uri,
                  expiresAt: DateTime.tryParse(text(_current?['expiresAt'])),
                ),
        ),
        const SectionLabel('Historial'),
        if (widget.codes.isEmpty)
          const EmptyText(
            'Todavía no hay códigos.',
            icon: Icons.qr_code_2_rounded,
          ),
        if (widget.codes.isNotEmpty)
          ListGroup(children: [for (final row in widget.codes) _codeRow(row)]),
      ],
    );
  }

  Widget _codeRow(Json row) {
    final used = row['usedAt'] != null;
    final expires = DateTime.tryParse(text(row['expiresAt']));
    final expired = expires != null && expires.isBefore(DateTime.now());
    final status = used ? 'Usado' : (expired ? 'Expirado' : 'Activo');
    final tone = used ? 'neutral' : (expired ? 'danger' : 'success');
    return ListRow(
      leading: Icon(
        row['platform'] == 'mobile'
            ? Icons.smartphone_rounded
            : Icons.desktop_windows_outlined,
        size: 20,
        color: AppColors.textSecondary,
      ),
      title: text(row['code']),
      subtitle:
          '${row['platform'] == 'mobile' ? 'Móvil' : 'Escritorio'} · ${relativeTime(row['createdAt'])}',
      trailing: StatusBadge(status, tone: tone),
    );
  }
}

/// Código de emparejamiento grande con su QR y la cuenta regresiva.
class PairingCodeCard extends StatelessWidget {
  const PairingCodeCard({
    super.key,
    required this.code,
    required this.qrData,
    this.expiresAt,
    this.caption,
  });
  final String code;
  final String qrData;
  final DateTime? expiresAt;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.qrPaper,
              borderRadius: BorderRadius.circular(18),
            ),
            child: QrImageView(
              data: qrData,
              size: 168,
              padding: EdgeInsets.zero,
              backgroundColor: AppColors.qrPaper,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            (caption ?? 'Código de emparejamiento').toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 8),
          SelectableText(
            code,
            style: monoStyle(
              context,
              size: 30,
              color: AppColors.text,
            ).copyWith(letterSpacing: 4, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              Icon(Icons.timer_outlined, size: 16, color: palette.accent),
              const Text(
                'Vence en ',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              CountdownText(
                expiresAt,
                style: monoStyle(context, size: 13, color: AppColors.text),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GhostButton(
            'Copiar código',
            expand: true,
            icon: Icons.copy_rounded,
            onPressed: () {
              copyText(code);
              showToast(context, 'Código copiado');
            },
          ),
        ],
      ),
    );
  }
}

class _UsersTab extends StatelessWidget {
  const _UsersTab({
    required this.businessId,
    required this.users,
    required this.onChanged,
  });
  final String businessId;
  final List<Json> users;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    return PageScroll(
      onRefresh: onChanged,
      children: [
        SectionLabel(
          'Usuarios con acceso',
          trailing: PrimaryButton(
            'Agregar usuario',
            icon: Icons.person_add_alt_rounded,
            compact: true,
            onPressed: () => _add(context),
          ),
        ),
        if (users.isEmpty)
          const EmptyText('Sin usuarios todavía.', icon: Icons.group_outlined),
        if (users.isNotEmpty)
          Reveal(
            child: ListGroup(
              children: [
                for (final user in users)
                  ListRow(
                    leading: LetterTile(
                      LetterTile.initials(text(user['name'])),
                      round: true,
                    ),
                    title: text(user['name']),
                    subtitle:
                        '${user['role'] == 'admin' ? 'Admin' : 'Cajero'} · ${text(user['email'], text(user['phone'], '—'))}',
                    trailing: StatusBadge(
                      user['active'] == false ? 'Inactivo' : 'Activo',
                      tone: user['active'] == false ? 'danger' : 'success',
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _add(BuildContext context) async {
    await showSheet(
      context,
      title: 'Agregar usuario',
      child: _AddUserForm(businessId: businessId, onCreated: onChanged),
    );
  }
}

class _AddUserForm extends StatefulWidget {
  const _AddUserForm({required this.businessId, required this.onCreated});
  final String businessId;
  final Future<void> Function() onCreated;

  @override
  State<_AddUserForm> createState() => _AddUserFormState();
}

class _AddUserFormState extends State<_AddUserForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  String _role = 'cashier';
  bool _saving = false;
  String _error = '';

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _error = '';
    });
    final navigator = Navigator.of(context);
    final host = navigator.context;
    try {
      final api = AppScope.of(context, listen: false).session.api;
      final result = asJson(
        await api.send(
          '/admin/businesses/${widget.businessId}/users',
          method: 'POST',
          body: {
            'name': _name.text.trim(),
            'username': _email.text.trim(),
            'email': _email.text.trim(),
            'phone': _phone.text.trim(),
            'role': _role,
          },
        ),
      );
      if (!host.mounted) return;
      final password = text(result['temporaryPassword']);
      navigator.pop();
      await showSecret(
        host,
        title: 'Usuario creado',
        lines: [
          'Usuario: ${text(result['username'])}',
          'Contraseña: $password',
        ],
        copyText: 'Usuario: ${text(result['username'])}\nContraseña: $password',
      );
      await widget.onCreated();
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledField(label: 'Nombre', controller: _name),
        LabeledField(
          label: 'Correo',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
        ),
        LabeledField(
          label: 'Teléfono',
          controller: _phone,
          keyboardType: TextInputType.phone,
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Rol',
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: AppColors.neutral, fontSize: 12.5),
          ),
        ),
        SegmentedTabs<String>(
          segments: const [
            Segment('cashier', 'Cajero'),
            Segment('admin', 'Admin'),
          ],
          value: _role,
          onChanged: (value) => setState(() => _role = value),
        ),
        const SizedBox(height: 18),
        ErrorText(_error),
        PrimaryButton(
          _saving ? 'Guardando...' : 'Crear',
          expand: true,
          loading: _saving,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class _LicensesTab extends StatelessWidget {
  const _LicensesTab({
    required this.businessId,
    required this.devices,
    required this.onChanged,
  });
  final String businessId;
  final List<Json> devices;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    return PageScroll(
      onRefresh: onChanged,
      children: [
        const SectionLabel('Licencias vinculadas a dispositivos'),
        if (devices.isEmpty)
          const EmptyText(
            'Sin licencias todavía.',
            icon: Icons.devices_other_rounded,
          ),
        for (final (i, device) in devices.indexed)
          Reveal(
            index: i,
            child: _DeviceRow(
              businessId: businessId,
              device: device,
              onChanged: onChanged,
            ),
          ),
      ],
    );
  }
}

class _DeviceRow extends StatefulWidget {
  const _DeviceRow({
    required this.businessId,
    required this.device,
    required this.onChanged,
  });
  final String businessId;
  final Json device;
  final Future<void> Function() onChanged;

  @override
  State<_DeviceRow> createState() => _DeviceRowState();
}

class _DeviceRowState extends State<_DeviceRow> {
  bool _revoking = false;

  Future<void> _revoke() async {
    final label = text(widget.device['label']);
    final ok = await confirm(
      context,
      '¿Revocar "$label"? Dejará de sincronizar de inmediato.',
    );
    if (!ok || !mounted) return;
    setState(() => _revoking = true);
    try {
      final api = AppScope.of(context, listen: false).session.api;
      await api.send(
        '/admin/businesses/${widget.businessId}/devices/${widget.device['id']}/revoke',
        method: 'POST',
      );
      await widget.onChanged();
    } catch (err) {
      if (mounted) showToast(context, '$err', error: true);
    } finally {
      if (mounted) setState(() => _revoking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final revoked = widget.device['revokedAt'] != null;
    final mobile = widget.device['platform'] == 'mobile';
    final theme = Theme.of(context).textTheme;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 12,
            children: [
              Icon(
                mobile
                    ? Icons.smartphone_rounded
                    : Icons.desktop_windows_outlined,
                color: AppColors.textSecondary,
              ),
              Expanded(
                child: Text(
                  '${mobile ? 'Móvil' : 'Escritorio'} · ${text(widget.device['label'])}',
                  style: theme.titleSmall,
                ),
              ),
              StatusBadge(
                revoked ? 'Revocada' : 'Activa',
                tone: revoked ? 'danger' : 'success',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Muted(
            'Activada ${relativeTime(widget.device['createdAt'])} · Últ. conexión ${relativeTime(widget.device['lastSeenAt'])}',
          ),
          if (!revoked) ...[
            const SizedBox(height: 14),
            GhostButton(
              _revoking ? 'Revocando...' : 'Revocar',
              danger: true,
              expand: true,
              loading: _revoking,
              onPressed: _revoke,
            ),
          ],
        ],
      ),
    );
  }
}
