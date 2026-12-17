import 'package:flutter/material.dart';

import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'login.dart';

class MetricsScreen extends StatefulWidget {
  const MetricsScreen({super.key});

  @override
  State<MetricsScreen> createState() => _MetricsScreenState();
}

class _MetricsScreenState extends State<MetricsScreen> {
  Json? _metrics;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = asJson(
        await AppScope.of(
          context,
          listen: false,
        ).session.api.get('/admin/metrics'),
      );
      if (!mounted) return;
      setState(() {
        _metrics = data;
        _error = '';
      });
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = '$err');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error.isNotEmpty && _metrics == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: ErrorText(_error, onRetry: _load),
      );
    }
    if (_metrics == null) return const Loading();
    final metrics = _metrics!;
    final desktop = (metrics['desktopLicenseCount'] as num?)?.toInt() ?? 0;
    final mobile = (metrics['mobileLicenseCount'] as num?)?.toInt() ?? 0;
    final total = desktop + mobile == 0 ? 1 : desktop + mobile;
    final palette = AppPalette.of(context);
    final stats = [
      ('Tiendas totales', metrics['totalClients'], Icons.storefront_rounded),
      (
        'Licencias activas',
        metrics['totalActiveLicenses'],
        Icons.verified_rounded,
      ),
      ('Usuarios totales', metrics['totalUsers'], Icons.group_rounded),
      (
        'Códigos generados',
        metrics['totalCodesGenerated'],
        Icons.qr_code_rounded,
      ),
    ];
    return PageScroll(
      onRefresh: _load,
      children: [
        const Muted('Panorama general de la red Absolute POS.'),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            for (final (i, (label, value, icon)) in stats.indexed)
              Reveal(
                index: i,
                child: StatTile(
                  label: label,
                  value: fmtCount(value),
                  icon: icon,
                ),
              ),
          ],
        ),
        const SectionLabel('Licencias por tipo de dispositivo'),
        Reveal(
          index: 4,
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bar(fraction: desktop / total, color: palette.accent),
                const SizedBox(height: 14),
                Row(
                  spacing: 18,
                  children: [
                    _Legend(
                      color: palette.accent,
                      label: 'Escritorio $desktop',
                    ),
                    _Legend(
                      color: AppColors.borderStrong,
                      label: 'Móvil $mobile',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Barra dividida en dos que crece al aparecer.
class _Bar extends StatelessWidget {
  const _Bar({required this.fraction, required this.color});
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: fraction),
      duration: Motion.of(context, const Duration(milliseconds: 900)),
      curve: Motion.ease,
      builder: (context, value, _) => ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 12,
          child: Row(
            children: [
              Expanded(
                flex: (value * 1000).round(),
                child: ColoredBox(color: color),
              ),
              const SizedBox(width: 3),
              Expanded(
                flex: ((1 - value) * 1000).round(),
                child: const ColoredBox(color: AppColors.borderStrong),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      ],
    );
  }
}

class AdminsScreen extends StatefulWidget {
  const AdminsScreen({super.key});

  @override
  State<AdminsScreen> createState() => _AdminsScreenState();
}

class _AdminsScreenState extends State<AdminsScreen> {
  List<Json> _items = [];
  String _error = '';
  bool _loading = true;
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await AppScope.of(
        context,
        listen: false,
      ).session.api.get('/platform-admins');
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

  Future<void> _create() async {
    if (_password.text.length < 6) {
      setState(() => _error = 'La contraseña debe tener al menos 6 caracteres');
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      final api = AppScope.of(context, listen: false).session.api;
      await api.send(
        '/platform-admins',
        method: 'POST',
        body: {
          'name': _name.text.trim(),
          'username': _username.text.trim(),
          'password': _password.text,
          if (_email.text.trim().isNotEmpty) 'email': _email.text.trim(),
        },
      );
      _name.clear();
      _username.clear();
      _email.clear();
      _password.clear();
      await _load();
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageScroll(
      onRefresh: _load,
      children: [
        const Muted('Operadores con acceso al panel.'),
        const SizedBox(height: 14),
        ErrorText(_error),
        if (_loading) const Loading(),
        if (_items.isNotEmpty)
          Reveal(
            child: ListGroup(
              children: [
                for (final admin in _items)
                  ListRow(
                    leading: LetterTile(
                      LetterTile.initials(text(admin['name'])),
                      round: true,
                    ),
                    title: text(admin['name']),
                    subtitle:
                        '@${text(admin['username'])} · ${text(admin['email'], '—')}',
                  ),
              ],
            ),
          ),
        const SectionLabel('Agregar administrador'),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabeledField(label: 'Nombre', controller: _name),
              LabeledField(label: 'Usuario', controller: _username),
              LabeledField(
                label: 'Correo',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
              ),
              LabeledField(
                label: 'Contraseña',
                controller: _password,
                obscure: true,
              ),
              PrimaryButton(
                _saving ? 'Guardando...' : 'Agregar',
                expand: true,
                loading: _saving,
                onPressed: _create,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _saved = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final admin = asJson(
        await AppScope.of(
          context,
          listen: false,
        ).session.api.get('/platform-admins/me'),
      );
      if (!mounted) return;
      _name.text = text(admin['name']);
      _email.text = text(admin['email']);
      setState(() => _loading = false);
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _error = '$err';
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _saved = false;
      _error = '';
    });
    try {
      await AppScope.of(
        context,
        listen: false,
      ).saveProfile(_name.text, _email.text);
      if (!mounted) return;
      setState(() => _saved = true);
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    if (_loading) return const Loading();
    final insets = MediaQuery.paddingOf(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, insets.bottom + 28),
      children: [
        const Muted('Ajustes de la cuenta administradora.'),
        const SizedBox(height: 18),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LabeledField(
                label: 'Nombre del administrador',
                controller: _name,
              ),
              LabeledField(
                label: 'Correo',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
              ),
              ErrorText(_error),
              PrimaryButton(
                _saving ? 'Guardando...' : (_saved ? 'Guardado' : 'Guardar'),
                expand: true,
                loading: _saving,
                icon: _saved ? Icons.check_rounded : null,
                onPressed: _save,
              ),
            ],
          ),
        ),
        const SectionLabel('Este teléfono'),
        AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Icon(
                model.biometrics
                    ? Icons.fingerprint_rounded
                    : Icons.phone_iphone_rounded,
                color: AppPalette.of(context).accent,
              ),
              Expanded(
                child: Muted(
                  model.biometrics
                      ? 'Entras con huella. La contraseña vuelve a pedirse si cierras sesión o si el acceso vence (12 horas).'
                      : 'Este dispositivo no tiene huella. La sesión sigue abierta hasta que venza o cierres sesión.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GhostButton(
          'Cerrar sesión',
          expand: true,
          danger: true,
          icon: Icons.logout_rounded,
          onPressed: model.logout,
        ),
      ],
    );
  }
}
