import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ui.dart';

/// Intro animada mientras la app arranca (justo después del splash del sistema).
/// Termina cuando acaba la animación y [ready] ya es true. Un toque la salta.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.ready, required this.onFinished});
  final bool ready;
  final VoidCallback onFinished;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  static const _length = Duration(milliseconds: 2400);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _length,
  );
  late final Animation<double> _wordmark = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.42, 0.72, curve: Motion.ease),
  );
  late final Animation<double> _footer = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.52, 0.8, curve: Motion.ease),
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.08, 1, curve: Curves.easeInOutCubic),
  );
  late final Animation<double> _glow = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.6, curve: Curves.easeOut),
  );

  bool _animationDone = false;
  bool _finished = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _controller.value = 1;
      _animationDone = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeFinish());
    } else {
      _controller.forward().whenComplete(() {
        _animationDone = true;
        _maybeFinish();
      });
    }
  }

  @override
  void didUpdateWidget(IntroScreen old) {
    super.didUpdateWidget(old);
    if (widget.ready && !old.ready) _maybeFinish();
  }

  void _maybeFinish({bool skip = false}) {
    if (_finished || !widget.ready || !(_animationDone || skip)) return;
    _finished = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _maybeFinish(skip: true),
        child: Stack(
          alignment: Alignment.center,
          children: [
            FadeTransition(
              opacity: _glow,
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.brand.withValues(alpha: 0.30),
                      AppColors.brand.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.68],
                  ),
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBrandMark(size: 120, duration: _length * 0.6),
                const SizedBox(height: 28),
                _Rise(
                  animation: _wordmark,
                  child: Column(
                    children: [
                      Text(
                        'Absolute Admin',
                        style: theme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 30,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Consola de plataforma',
                        style: theme.bodyMedium?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.paddingOf(context).bottom + 48,
              child: _Rise(
                animation: _footer,
                child: Column(
                  spacing: 14,
                  children: [
                    Container(
                      width: 120,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      alignment: Alignment.centerLeft,
                      child: AnimatedBuilder(
                        animation: _progress,
                        builder: (context, _) => FractionallySizedBox(
                          widthFactor: _progress.value,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.platform,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      'ABSOLUTE SYSTEMS',
                      style: theme.labelSmall?.copyWith(letterSpacing: 3.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Rise extends StatelessWidget {
  const _Rise({required this.animation, required this.child});
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) => Opacity(
        opacity: animation.value,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - animation.value)),
          child: child,
        ),
      ),
    );
  }
}
