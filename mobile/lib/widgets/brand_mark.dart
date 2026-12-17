import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Marca de circuito de Absolute Systems, dibujada en vectores.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Absolute Systems',
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: const BrandMarkPainter(),
      ),
    );
  }
}

/// La marca entrando: el círculo gira y crece, los trazos se dibujan y aparecen los nodos.
/// Con "reducir movimiento" se muestra completa.
class AnimatedBrandMark extends StatefulWidget {
  const AnimatedBrandMark({
    super.key,
    this.size = 120,
    this.duration = const Duration(milliseconds: 1500),
    this.onDone,
  });
  final double size;
  final Duration duration;
  final VoidCallback? onDone;

  @override
  State<AnimatedBrandMark> createState() => _AnimatedBrandMarkState();
}

class _AnimatedBrandMarkState extends State<AnimatedBrandMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _controller.value = 1;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => widget.onDone?.call(),
      );
    } else {
      _controller.forward().whenComplete(() => widget.onDone?.call());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _phase(double t, double start, double end, Curve curve) =>
      curve.transform(((t - start) / (end - start)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Absolute Systems',
      image: true,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            return CustomPaint(
              size: Size.square(widget.size),
              painter: BrandMarkPainter(
                circle: _phase(t, 0, 0.45, Motion.spring),
                traces: _phase(t, 0.2, 0.75, Curves.easeInOutCubic),
                nodes: _phase(t, 0.62, 1, Curves.easeOutBack),
              ),
            );
          },
        ),
      ),
    );
  }
}

class BrandMarkPainter extends CustomPainter {
  const BrandMarkPainter({this.circle = 1, this.traces = 1, this.nodes = 1});

  /// Avance de cada parte, de 0 a 1.
  final double circle;
  final double traces;
  final double nodes;

  static const _paths = <List<Offset>>[
    [Offset(31, 33), Offset(41, 33), Offset(41, 45)],
    [Offset(31, 58), Offset(43, 58), Offset(43, 78)],
    [Offset(53, 31), Offset(53, 45), Offset(61, 53), Offset(61, 78)],
    [Offset(67, 31), Offset(67, 47), Offset(78, 47)],
    [Offset(22, 70), Offset(34, 70)],
  ];

  static const _nodes = [
    Offset(31, 33),
    Offset(41, 48.5),
    Offset(31, 58),
    Offset(53, 31),
    Offset(67, 31),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    canvas.scale(scale);

    if (circle > 0) {
      canvas.save();
      canvas.translate(50, 50);
      canvas.rotate((1 - circle) * -math.pi / 6);
      canvas.scale(0.5 + 0.5 * circle);
      canvas.drawCircle(
        Offset.zero,
        50,
        Paint()
          ..color = AppColors.brand.withValues(alpha: circle.clamp(0.0, 1.0)),
      );
      canvas.restore();
    }

    final line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (traces > 0) {
      final frame = Path()
        ..addRRect(RRect.fromLTRBR(22, 22, 78, 78, const Radius.circular(11)));
      _drawPartial(canvas, frame, (traces / 0.6).clamp(0.0, 1.0), line);
      for (var i = 0; i < _paths.length; i++) {
        final start = 0.25 + i * 0.08;
        final local = ((traces - start) / 0.45).clamp(0.0, 1.0);
        if (local <= 0) continue;
        final points = _paths[i];
        final path = Path()..moveTo(points.first.dx, points.first.dy);
        for (final p in points.skip(1)) {
          path.lineTo(p.dx, p.dy);
        }
        _drawPartial(canvas, path, local, line);
      }
    }

    if (nodes > 0) {
      final fill = Paint()..color = AppColors.brand;
      final ring = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6;
      for (var i = 0; i < _nodes.length; i++) {
        final local = ((nodes - i * 0.08) / 0.68).clamp(0.0, 1.0);
        if (local <= 0) continue;
        final r = 3.6 * local;
        canvas.drawCircle(_nodes[i], r, fill);
        canvas.drawCircle(_nodes[i], r, ring);
      }
    }
  }

  void _drawPartial(Canvas canvas, Path path, double progress, Paint paint) {
    if (progress >= 1) {
      canvas.drawPath(path, paint);
      return;
    }
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) =>
      old.circle != circle || old.traces != traces || old.nodes != nodes;
}
