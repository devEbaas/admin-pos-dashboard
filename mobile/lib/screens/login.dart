import 'package:flutter/material.dart';

import '../app_model.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final TextEditingController _identifier;
  late final TextEditingController _password;
  late final TextEditingController _base;
  String _error = '';
  bool _loading = false;
  bool _changeServer = false;

  @override
  void initState() {
    super.initState();
    final session = AppScope.of(context, listen: false).session;
    _identifier = TextEditingController();
    _password = TextEditingController();
    _base = TextEditingController(text: session.apiBase);
  }

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    _base.dispose();
    super.dispose();
  }

  bool _useSavedServer(AppModel model) =>
      model.session.apiBaseSaved && !_changeServer;

  Future<void> _submit() async {
    final model = AppScope.of(context, listen: false);
    final base = _useSavedServer(model) ? model.session.apiBase : _base.text;
    if (_identifier.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Ingresa tu correo y contraseña.');
      return;
    }
    if (base.trim().isEmpty) {
      setState(() => _error = 'Escribe la URL del servidor.');
      return;
    }
    setState(() {
      _error = '';
      _loading = true;
    });
    try {
      await model.login(_identifier.text.trim(), _password.text, base);
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            SizedBox(
              height: 48,
              child: model.session.hasToken
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: GhostButton(
                        'Volver',
                        icon: Icons.arrow_back_rounded,
                        compact: true,
                        onPressed: model.cancelPassword,
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 24),
            const Reveal(
              child: Align(
                alignment: Alignment.centerLeft,
                child: BrandMark(size: 56),
              ),
            ),
            const SizedBox(height: 28),
            Reveal(
              index: 1,
              child: Text('Entra a la consola', style: theme.displaySmall),
            ),
            const SizedBox(height: 10),
            Reveal(
              index: 2,
              child: Text(
                'Absolute Admin · administra POS, Comanda y Agro desde el teléfono.',
                style: theme.bodyMedium?.copyWith(color: AppColors.textMuted),
              ),
            ),
            const SizedBox(height: 36),
            Reveal(
              index: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!_useSavedServer(model))
                    LabeledField(
                      label: 'Servidor',
                      controller: _base,
                      icon: Icons.dns_outlined,
                      mono: true,
                      keyboardType: TextInputType.url,
                      hint: 'https://tu-servidor.com',
                      textInputAction: TextInputAction.next,
                    ),
                  LabeledField(
                    label: 'Correo',
                    controller: _identifier,
                    icon: Icons.person_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                  ),
                  LabeledField(
                    label: 'Contraseña',
                    controller: _password,
                    icon: Icons.lock_outline_rounded,
                    obscure: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                  ),
                  ErrorText(_error),
                  const SizedBox(height: 6),
                  PrimaryButton(
                    _loading ? 'Ingresando...' : 'Ingresar',
                    expand: true,
                    loading: _loading,
                    onPressed: _submit,
                  ),
                  if (_useSavedServer(model)) ...[
                    const SizedBox(height: 10),
                    Center(
                      child: TextButton(
                        onPressed: () => setState(() => _changeServer = true),
                        child: const Text('Cambiar servidor'),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 16),
                    Text(
                      'Al entrar, la próxima vez desbloqueas con huella.',
                      textAlign: TextAlign.center,
                      style: theme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 48),
            Text(
              'ABSOLUTE SYSTEMS',
              textAlign: TextAlign.center,
              style: theme.labelSmall?.copyWith(letterSpacing: 3.5),
            ),
          ],
        ),
      ),
    );
  }
}

class AppScope extends InheritedNotifier<AppModel> {
  const AppScope({super.key, required AppModel model, required super.child})
    : super(notifier: model);

  static AppModel of(BuildContext context, {bool listen = true}) {
    final scope = listen
        ? context.dependOnInheritedWidgetOfExactType<AppScope>()
        : context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope no está en el árbol');
    return scope!.notifier!;
  }
}
