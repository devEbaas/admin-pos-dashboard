// Genera los PNG del ícono de la app en assets/brand/.
//
//   flutter test tool/render_app_icon_test.dart
//   dart run flutter_launcher_icons
//
// El ícono sigue el estilo de la marca (circuito blanco sobre círculo azul) pero no es el logo
// de Absolute Systems: los trazos dibujan una "A" de Admin, con nodos en los extremos.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

const _background = ui.Color(0xFF0B0F15);
const _blueTop = ui.Color(0xFF2A97E0);
const _blueBottom = ui.Color(0xFF1668A3);
const _white = ui.Color(0xFFFFFFFF);

void main() {
  test('ícono de la app', () async {
    // Ícono completo (Android antiguo e iOS): fondo oscuro y emblema grande.
    await _write('app-icon.png', background: true, emblemScale: 0.80);
    // Capa frontal del ícono adaptativo. flutter_launcher_icons le agrega 16% de margen por lado,
    // así que 0.88 deja el emblema en ~65 dp, dentro de la zona segura (66 de 108 dp).
    await _write('app-icon-foreground.png', emblemScale: 0.88);
    // Ícono monocromo (íconos temáticos de Android 13+): solo los trazos.
    await _write(
      'app-icon-monochrome.png',
      emblemScale: 0.88,
      monochrome: true,
    );
  });
}

Future<void> _write(
  String name, {
  bool background = false,
  required double emblemScale,
  bool monochrome = false,
}) async {
  const size = 1024.0;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  if (background) {
    canvas.drawRect(
      const ui.Rect.fromLTWH(0, 0, size, size),
      ui.Paint()..color = _background,
    );
  }
  final emblem = size * emblemScale;
  canvas.translate((size - emblem) / 2, (size - emblem) / 2);
  canvas.scale(emblem / 100);
  _paintEmblem(canvas, monochrome: monochrome);
  final image = await recorder.endRecording().toImage(
    size.toInt(),
    size.toInt(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File('assets/brand/$name').writeAsBytesSync(bytes!.buffer.asUint8List());
}

/// Emblema en un lienzo de 100 × 100.
void _paintEmblem(ui.Canvas canvas, {required bool monochrome}) {
  const center = ui.Offset(50, 50);
  ui.Color blueAt(double y) => ui.Color.lerp(_blueTop, _blueBottom, y / 100)!;
  if (!monochrome) {
    canvas.drawCircle(
      center,
      50,
      ui.Paint()
        ..shader = ui.Gradient.linear(
          const ui.Offset(50, 0),
          const ui.Offset(50, 100),
          [_blueTop, _blueBottom],
        ),
    );
    // Brillo suave arriba, dentro del círculo, para que no se vea plano.
    canvas.save();
    canvas.clipPath(
      ui.Path()..addOval(ui.Rect.fromCircle(center: center, radius: 50)),
    );
    canvas.drawCircle(
      const ui.Offset(50, 18),
      46,
      ui.Paint()
        ..shader = ui.Gradient.radial(const ui.Offset(50, 18), 46, [
          const ui.Color(0x2EFFFFFF),
          const ui.Color(0x00FFFFFF),
        ]),
    );
    canvas.restore();
  }

  final line = ui.Paint()
    ..color = _white
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 5.6
    ..strokeCap = ui.StrokeCap.round
    ..strokeJoin = ui.StrokeJoin.round;

  // La "A": dos pistas que salen de nodos abajo, suben rectas y se juntan en diagonal arriba.
  canvas.drawPath(
    ui.Path()
      ..moveTo(30, 76)
      ..lineTo(30, 63)
      ..lineTo(50, 29)
      ..lineTo(70, 63)
      ..lineTo(70, 76),
    line,
  );
  // Travesaño, una pista que baja del centro y el tallo del nodo de arriba.
  canvas.drawLine(const ui.Offset(35.3, 54), const ui.Offset(64.7, 54), line);
  canvas.drawLine(const ui.Offset(50, 54), const ui.Offset(50, 65.4), line);
  canvas.drawLine(const ui.Offset(50, 29), const ui.Offset(50, 25.4), line);

  // Nodos: anillos con el centro del color del círculo (o hueco en monocromo).
  const nodes = [
    ui.Offset(50, 21),
    ui.Offset(30, 76),
    ui.Offset(70, 76),
    ui.Offset(50, 70),
  ];
  for (final node in nodes) {
    canvas.drawCircle(
      node,
      4.6,
      monochrome
          ? (ui.Paint()..blendMode = ui.BlendMode.clear)
          : (ui.Paint()..color = blueAt(node.dy)),
    );
    canvas.drawCircle(
      node,
      4.6,
      ui.Paint()
        ..color = _white
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }
}
