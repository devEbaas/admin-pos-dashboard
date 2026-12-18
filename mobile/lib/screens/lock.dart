import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'login.dart';

/// Desbloqueo con huella. La huella solo abre el token que ya guardó el teléfono.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  String _error = '';
  bool _busy = false;
  bool _unlocked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prompt());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _prompt() async {
    if (_busy || _unlocked) return;
    final model = AppScope.of(context, listen: false);
    setState(() {
      _busy = true;
      _error = '';
    });
    final ok = await model.session.unlock();
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _busy = false;
        _error = 'No se desbloqueó. Puedes intentar de nuevo o entrar con contraseña.';
      });
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _unlocked = true);
    await Future.delayed(Motion.of(context, const Duration(milliseconds: 650)));
    if (mounted) model.unlock();
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final admin = model.session.admin;
    final name = text(admin?['name'], text(admin?['username']));
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              const BrandMark(size: 64),
              const SizedBox(height: 22),
              Text('Hola de nuevo', style: theme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                name.isEmpty ? 'Sesión guardada' : 'Sesión guardada · $name',
                style: theme.bodyMedium?.copyWith(color: AppColors.textMuted),
              ),
              const Spacer(flex: 2),
              _FingerprintButton(
                pulse: _pulse,
                unlocked: _unlocked,
                onTap: _prompt,
              ),
              const SizedBox(height: 22),
              AnimatedSwitcher(
                duration: Motion.of(context, Motion.tab),
                child: Text(
                  _unlocked ? 'Listo' : 'Toca para desbloquear con huella',
                  key: ValueKey(_unlocked),
                  style: theme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (_error.isNotEmpty) ...[
                const SizedBox(height: 16),
                ErrorText(_error),
              ],
              const Spacer(flex: 3),
              GhostButton(
                'Entrar con contraseña',
                expand: true,
                onPressed: model.askPassword,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FingerprintButton extends StatelessWidget {
  const _FingerprintButton({
    required this.pulse,
    required this.unlocked,
    required this.onTap,
  });
  final Animation<double> pulse;
  final bool unlocked;
  final VoidCallback onTap;

  static const _size = 112.0;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final duration = Motion.of(context, const Duration(milliseconds: 500));
    return Pressable(
      onTap: onTap,
      scale: 0.94,
      semanticLabel: 'Desbloquear con huella',
      child: SizedBox.square(
        dimension: _size * 1.8,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (!unlocked)
              for (final offset in const [0.0, 0.5])
                AnimatedBuilder(
                  animation: pulse,
                  builder: (context, _) {
                    final t = (pulse.value + offset) % 1;
                    return Opacity(
                      opacity: pulse.isAnimating ? (1 - t) * 0.9 : 0,
                      child: Container(
                        width: _size * (1 + 0.75 * t),
                        height: _size * (1 + 0.75 * t),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: palette.ring, width: 1.5),
                        ),
                      ),
                    );
                  },
                ),
            AnimatedContainer(
              duration: duration,
              width: _size,
              height: _size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: unlocked
                    ? AppColors.success.withValues(alpha: 0.14)
                    : palette.tint,
                border: Border.all(
                  color: unlocked
                      ? AppColors.success.withValues(alpha: 0.4)
                      : palette.ring,
                ),
              ),
              child: AnimatedSwitcher(
                duration: duration,
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: CurvedAnimation(
                    parent: animation,
                    curve: Motion.spring,
                  ),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: unlocked
                    ? const Icon(
                        Icons.check_rounded,
                        key: ValueKey('ok'),
                        size: 48,
                        color: AppColors.success,
                      )
                    : Icon(
                        Icons.fingerprint_rounded,
                        key: const ValueKey('fp'),
                        size: 54,
                        color: palette.accent,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
