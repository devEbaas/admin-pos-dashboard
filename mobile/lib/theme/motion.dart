import 'package:flutter/widgets.dart';

/// Tiempos y curvas de la app. Todo lo que se mueve sale de aquí.
abstract final class Motion {
  static const enter = Duration(milliseconds: 550);
  static const exit = Duration(milliseconds: 300);
  static const tab = Duration(milliseconds: 220);
  static const indicator = Duration(milliseconds: 500);
  static const fast = Duration(milliseconds: 180);
  static const stagger = Duration(milliseconds: 55);

  /// Salida rápida y frenado largo: entradas de pantalla y listas.
  static const ease = Cubic(0.2, 0.8, 0.2, 1);

  /// Pequeño rebote: indicadores y selección.
  static const spring = Cubic(0.3, 1.35, 0.5, 1);

  /// Con "reducir movimiento" activo no se anima nada.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], o cero si el sistema pide reducir movimiento.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
