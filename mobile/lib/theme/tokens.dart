import 'package:flutter/material.dart';

/// Paleta fija de la app (solo modo oscuro). Las pantallas no la usan
/// directo: leen [AppPalette] desde el tema o usan los widgets de `widgets/`.
abstract final class AppColors {
  static const background = Color(0xFF0B0F15);
  static const surface = Color(0xFF121821);
  static const surfaceRaised = Color(0xFF1A212C);
  static const surfaceSunken = Color(0xFF0E131B);
  static const surfaceSelected = Color(0xFF222B39);
  static const border = Color(0xFF1F2733);
  static const borderStrong = Color(0xFF273141);
  static const divider = Color(0xFF1C2430);

  static const text = Color(0xFFEEF2F7);
  static const textSecondary = Color(0xFFB4BFCE);
  static const textMuted = Color(0xFF8E9AAD);
  static const placeholder = Color(0xFF748197);

  /// Azul del logo de Absolute Systems.
  static const brand = Color(0xFF1C7FC4);

  /// Acento a nivel plataforma (login, huella, hub).
  static const platform = Color(0xFF3D9BE9);

  static const success = Color(0xFF4FE09A);
  static const danger = Color(0xFFFF9384);

  /// Avisos (pago por vencer). Ámbar, más claro que el acento de Agro.
  static const warning = Color(0xFFF2B544);
  static const neutral = Color(0xFFA9B4C4);

  static const glass = Color(0xCC141A24);

  /// Fondo claro del QR, para que lo lea cualquier cámara.
  static const qrPaper = Color(0xFFF4F7FB);
}

abstract final class AppFonts {
  static const display = 'SpaceGrotesk';
  static const body = 'Inter';
  static const mono = 'JetBrainsMono';
}

abstract final class AppRadius {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 28.0;
}

/// Colores que dependen de la app actual. Se anima entre apps con [lerp].
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({required this.accent});

  factory AppPalette.platform() => const AppPalette(accent: AppColors.platform);

  final Color accent;

  /// Fondo teñido del acento (chips, mosaicos, tab activo).
  Color get tint => accent.withValues(alpha: 0.14);

  /// Contorno sutil del acento.
  Color get ring => accent.withValues(alpha: 0.30);

  /// Texto sobre un botón relleno de acento.
  Color get onAccent => AppColors.background;

  @override
  AppPalette copyWith({Color? accent}) =>
      AppPalette(accent: accent ?? this.accent);

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(accent: Color.lerp(accent, other.accent, t)!);
  }

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? AppPalette.platform();
}
