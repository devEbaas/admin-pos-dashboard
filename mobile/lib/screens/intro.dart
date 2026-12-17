import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

// Splash animado con el logo de Absolute Systems, el mismo de absolute-mobile, sobre fondo oscuro.
//
// El logo se corta en tres franjas para animarlas por separado: emblema (filas 0–977),
// "ABSOLUTE" (977–1222) y "SYSTEMS" (1222–1465). Los cortes caen en el hueco entre bloques.
// El texto del logo es azul marino y no se lee sobre oscuro, así que se pinta claro;
// el emblema conserva sus colores.
const _asset = 'assets/brand/absolute.png';
const _artW = 1149.0;
const _artH = 1465.0;
const _emblemEnd = 977.0;
const _wordEnd = 1222.0;
const _circleCenterY = 470.0;
const _circleRadius = 470.0;

/// Azul del círculo del logo.
const _logoBlue = Color(0xFF1876AD);

/// Intro mientras la app arranca (justo después del splash del sistema).
/// Termina cuando acaba la animación de entrada y [ready] ya es true. Un toque la salta.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.ready, required this.onFinished});
  final bool ready;
  final VoidCallback onFinished;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with TickerProviderStateMixin {
  static const _length = Duration(milliseconds: 2400);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: _length,
  );
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final List<CurvedAnimation> _curves = [];
  late final Animation<double> _glow = _at(0.00, 0.45, Curves.easeOutCubic);
  late final Animation<double> _emblem = _at(0.02, 0.42, Curves.easeOutBack);
  late final Animation<double> _emblemFade = _at(0.02, 0.20, Curves.easeOut);
  late final Animation<double> _ring1 = _at(0.14, 0.60, Curves.easeOutCubic);
  late final Animation<double> _ring2 = _at(0.22, 0.68, Curves.easeOutCubic);
  late final Animation<double> _sweep = _at(0.36, 0.62, Curves.easeInOut);
  late final Animation<double> _word1 = _at(0.30, 0.55, Curves.easeOutCubic);
  late final Animation<double> _word2 = _at(0.42, 0.66, Curves.easeOutCubic);
  late final Animation<double> _loader = _at(0.62, 0.78, Curves.easeOut);

  bool _started = false;
  bool _animationDone = false;
  bool _finished = false;

  Animation<double> _at(double from, double to, Curve curve) {
    final animation = CurvedAnimation(
      parent: _intro,
      curve: Interval(from, to, curve: curve),
    );
    _curves.add(animation);
    return animation;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    precacheImage(const AssetImage(_asset), context);
    if (Motion.reduced(context)) {
      _intro.value = 1;
      _animationDone = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeFinish());
    } else {
      _loop.repeat();
      _intro.forward().whenComplete(() {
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
    for (final curve in _curves) {
      curve.dispose();
    }
    _intro.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = math.min(size.width * 0.58, 300.0);
    final s = width / _artW;
    final animate = !Motion.reduced(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _maybeFinish(skip: true),
          child: Semantics(
            label: 'Absolute Systems, cargando',
            child: ExcludeSemantics(
              child: Stack(
                children: [
                  Align(
                    alignment: const Alignment(0, -0.12),
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_intro, _loop]),
                      builder: (context, _) {
                        // Respiración suave del emblema una vez terminada la entrada.
                        final breathe = animate && _intro.isCompleted
                            ? 1 + 0.012 * math.sin(_loop.value * 2 * math.pi)
                            : 1.0;
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: width,
                              height: _emblemEnd * s,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned.fill(
                                    child: CustomPaint(
                                      painter: _HaloPainter(
                                        center: Offset(
                                          width / 2,
                                          _circleCenterY * s,
                                        ),
                                        radius: _circleRadius * s,
                                        glow: _glow.value,
                                        ring1: _ring1.value,
                                        ring2: _ring2.value,
                                      ),
                                    ),
                                  ),
                                  Opacity(
                                    opacity: _emblemFade.value.clamp(0.0, 1.0),
                                    child: Transform.scale(
                                      scale:
                                          (0.6 + 0.4 * _emblem.value) * breathe,
                                      alignment: const Alignment(
                                        0,
                                        (_circleCenterY / _emblemEnd) * 2 - 1,
                                      ),
                                      child: _Sweep(
                                        t: _sweep.value,
                                        child: _Band(
                                          from: 0,
                                          to: _emblemEnd,
                                          width: width,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _Reveal(
                              t: _word1.value,
                              child: _Band(
                                from: _emblemEnd,
                                to: _wordEnd,
                                width: width,
                                tint: AppColors.text,
                              ),
                            ),
                            _Reveal(
                              t: _word2.value,
                              child: _Band(
                                from: _wordEnd,
                                to: _artH,
                                width: width,
                                tint: AppColors.text,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  if (animate)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: MediaQuery.paddingOf(context).bottom + 56,
                      child: Center(
                        child: AnimatedBuilder(
                          animation: Listenable.merge([_loader, _loop]),
                          builder: (context, _) => Opacity(
                            opacity: _loader.value.clamp(0.0, 1.0),
                            child: _LoaderBar(t: _loop.value),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Una franja horizontal del logo: solo las filas [from]–[to] (px del arte original).
/// Con [tint] la franja se pinta de ese color (para el texto sobre fondo oscuro).
class _Band extends StatelessWidget {
  const _Band({
    required this.from,
    required this.to,
    required this.width,
    this.tint,
  });

  final double from;
  final double to;
  final double width;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final scale = width / _artW;
    final fullH = _artH * scale;
    final bandH = (to - from) * scale;
    // Alignment.y que deja a la vista la ventana [from, to]: (bandH − fullH) · (y + 1) / 2 = −from · scale.
    final y = 2 * (from * scale) / (fullH - bandH) - 1;
    Widget image = Image.asset(
      _asset,
      width: width,
      height: fullH,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
    );
    if (tint != null) {
      image = ColorFiltered(
        colorFilter: ColorFilter.mode(tint!, BlendMode.srcIn),
        child: image,
      );
    }
    return SizedBox(
      width: width,
      height: bandH,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment(0, y),
          minWidth: width,
          maxWidth: width,
          minHeight: fullH,
          maxHeight: fullH,
          child: image,
        ),
      ),
    );
  }
}

/// Cortina de izquierda a derecha con un leve ascenso y fundido.
class _Reveal extends StatelessWidget {
  const _Reveal({required this.t, required this.child});

  final double t;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = t.clamp(0.0, 1.0);
    return Opacity(
      opacity: Curves.easeOut.transform(p),
      child: Transform.translate(
        offset: Offset(0, 14 * (1 - p)),
        child: ClipRect(clipper: _LeftToRight(p), child: child),
      ),
    );
  }
}

class _LeftToRight extends CustomClipper<Rect> {
  const _LeftToRight(this.progress);

  final double progress;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * progress, size.height);

  @override
  bool shouldReclip(_LeftToRight old) => old.progress != progress;
}

/// Destello diagonal que cruza el emblema, recortado a sus píxeles opacos.
class _Sweep extends StatelessWidget {
  const _Sweep({required this.t, required this.child});

  final double t;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (t <= 0 || t >= 1) return child;
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (rect) => LinearGradient(
        begin: Alignment(-2.5 + 4 * t, -0.6),
        end: Alignment(-1.5 + 4 * t, 0.6),
        colors: const [Color(0x00FFFFFF), Color(0x8CFFFFFF), Color(0x00FFFFFF)],
      ).createShader(rect),
      child: child,
    );
  }
}

/// Resplandor detrás del emblema y dos ondas que salen de su borde.
/// Sobre fondo oscuro van un poco más fuertes que en absolute-mobile para que se noten.
class _HaloPainter extends CustomPainter {
  _HaloPainter({
    required this.center,
    required this.radius,
    required this.glow,
    required this.ring1,
    required this.ring2,
  });

  final Offset center;
  final double radius;
  final double glow;
  final double ring1;
  final double ring2;

  @override
  void paint(Canvas canvas, Size size) {
    final g = glow.clamp(0.0, 1.0);
    if (g > 0) {
      final r = radius * (1.35 + 0.65 * g);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              _logoBlue.withValues(alpha: 0.30 * g),
              _logoBlue.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
    }
    _ring(canvas, ring1);
    _ring(canvas, ring2);
  }

  void _ring(Canvas canvas, double p) {
    if (p <= 0 || p >= 1) return;
    canvas.drawCircle(
      center,
      radius * (1.0 + 0.55 * p),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - p) + 0.5
        ..color = _logoBlue.withValues(alpha: 0.5 * (1 - p)),
    );
  }

  @override
  bool shouldRepaint(_HaloPainter old) =>
      old.glow != glow ||
      old.ring1 != ring1 ||
      old.ring2 != ring2 ||
      old.radius != radius ||
      old.center != center;
}

/// Barra de carga indeterminada: un segmento que va y viene por la pista.
class _LoaderBar extends StatelessWidget {
  const _LoaderBar({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) {
    const track = 96.0, seg = 34.0, h = 3.0;
    final x = Curves.easeInOut.transform(t) * (track - seg);
    return ClipRRect(
      borderRadius: BorderRadius.circular(h),
      child: Container(
        width: track,
        height: h,
        color: _logoBlue.withValues(alpha: 0.22),
        alignment: Alignment.centerLeft,
        child: Transform.translate(
          offset: Offset(x, 0),
          child: Container(
            width: seg,
            height: h,
            decoration: BoxDecoration(
              color: AppColors.platform,
              borderRadius: BorderRadius.circular(h),
            ),
          ),
        ),
      ),
    );
  }
}
