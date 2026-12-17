import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'motion.dart';
import 'tokens.dart';

export 'motion.dart';
export 'tokens.dart';

/// Estilo de la app. Las pantallas no eligen colores ni tipografía:
/// usan [Theme.of], [AppPalette] y los widgets de `widgets/`.
///
/// [accentTheme] se aplica encima al entrar a una app (el hex viene del API).
ThemeData buildTheme({Color accent = AppColors.platform}) {
  final scheme = ColorScheme.dark(
    primary: accent,
    onPrimary: AppColors.background,
    secondary: accent,
    onSecondary: AppColors.background,
    surface: AppColors.background,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textMuted,
    surfaceContainerLowest: AppColors.surfaceSunken,
    surfaceContainerLow: AppColors.surface,
    surfaceContainer: AppColors.surface,
    surfaceContainerHigh: AppColors.surfaceRaised,
    surfaceContainerHighest: AppColors.surfaceRaised,
    outline: AppColors.borderStrong,
    outlineVariant: AppColors.border,
    error: AppColors.danger,
    onError: AppColors.background,
  );
  final text = _textTheme();
  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.md),
    borderSide: const BorderSide(color: AppColors.borderStrong),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    fontFamily: AppFonts.body,
    textTheme: text,
    scaffoldBackgroundColor: AppColors.background,
    canvasColor: AppColors.background,
    hintColor: AppColors.textMuted,
    dividerColor: AppColors.divider,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    extensions: [AppPalette(accent: accent)],
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: RiseTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: const TextStyle(color: AppColors.placeholder),
      labelStyle: const TextStyle(color: AppColors.textMuted),
      floatingLabelStyle: TextStyle(color: accent),
      prefixIconColor: AppColors.textMuted,
      suffixIconColor: AppColors.textMuted,
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: accent, width: 1.4),
      ),
      errorBorder: fieldBorder.copyWith(
        borderSide: const BorderSide(color: AppColors.danger),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: AppColors.background,
        disabledBackgroundColor: AppColors.surfaceRaised,
        disabledForegroundColor: AppColors.textMuted,
        minimumSize: const Size(44, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surfaceRaised,
        foregroundColor: AppColors.text,
        minimumSize: const Size(44, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        side: const BorderSide(color: AppColors.borderStrong),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent,
        minimumSize: const Size(44, 44),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textSecondary,
        selectedBackgroundColor: accent.withValues(alpha: 0.14),
        selectedForegroundColor: accent,
        side: const BorderSide(color: AppColors.borderStrong),
        textStyle: text.labelLarge,
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: AppColors.text,
      unselectedLabelColor: AppColors.textMuted,
      labelStyle: text.labelLarge,
      unselectedLabelStyle: text.labelLarge,
      indicatorColor: accent,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: AppColors.divider,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    dropdownMenuTheme: const DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.surfaceRaised),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      modalBackgroundColor: AppColors.surface,
      dragHandleColor: AppColors.borderStrong,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyLarge,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surfaceRaised,
      contentTextStyle: text.bodyMedium?.copyWith(color: AppColors.text),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: accent,
      linearTrackColor: AppColors.divider,
    ),
    iconTheme: const IconThemeData(color: AppColors.textSecondary, size: 22),
  );
}

TextTheme _textTheme() {
  const display = TextStyle(
    fontFamily: AppFonts.display,
    color: AppColors.text,
    letterSpacing: -0.6,
  );
  const body = TextStyle(fontFamily: AppFonts.body, color: AppColors.text);
  return TextTheme(
    displaySmall: display.copyWith(
      fontSize: 34,
      fontWeight: FontWeight.w600,
      height: 1.08,
    ),
    headlineMedium: display.copyWith(
      fontSize: 30,
      fontWeight: FontWeight.w600,
      height: 1.1,
    ),
    headlineSmall: display.copyWith(
      fontSize: 26,
      fontWeight: FontWeight.w600,
      height: 1.15,
    ),
    titleLarge: display.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
    ),
    titleMedium: body.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
    titleSmall: body.copyWith(fontSize: 14.5, fontWeight: FontWeight.w600),
    bodyLarge: body.copyWith(fontSize: 15.5, height: 1.45),
    bodyMedium: body.copyWith(
      fontSize: 14.5,
      height: 1.45,
      color: AppColors.textSecondary,
    ),
    bodySmall: body.copyWith(
      fontSize: 12.5,
      height: 1.4,
      color: AppColors.textMuted,
    ),
    labelLarge: body.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
    labelMedium: body.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
    labelSmall: body.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 1,
      color: AppColors.textMuted,
    ),
  );
}

/// Estilo monoespaciado para claves, hardware ID y slugs.
TextStyle monoStyle(BuildContext context, {double size = 13.5, Color? color}) =>
    TextStyle(
      fontFamily: AppFonts.mono,
      fontSize: size,
      fontWeight: FontWeight.w500,
      color: color ?? AppColors.textSecondary,
    );

/// Tema con el acento de la app actual encima del tema base.
ThemeData accentTheme(ThemeData base, String? hex) {
  final accent = parseHex(hex);
  if (accent == null) return base;
  return buildTheme(accent: accent);
}

Color? parseHex(String? hex) {
  if (hex == null) return null;
  final raw = hex.replaceFirst('#', '').trim();
  if (raw.length != 6) return null;
  final value = int.tryParse(raw, radix: 16);
  if (value == null) return null;
  return Color(0xFF000000 | value);
}

/// Al empujar una pantalla: sube 18 px y aparece. Al salir, lo inverso.
class RiseTransitionsBuilder extends PageTransitionsBuilder {
  const RiseTransitionsBuilder();

  @override
  Duration get transitionDuration => Motion.enter;

  @override
  Duration get reverseTransitionDuration => Motion.exit;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Motion.reduced(context)) return child;
    final enter = CurvedAnimation(
      parent: animation,
      curve: Motion.ease,
      reverseCurve: Curves.easeIn,
    );
    final behind = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Motion.ease,
    );
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.6).animate(behind),
      child: FadeTransition(
        opacity: enter,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.025),
            end: Offset.zero,
          ).animate(enter),
          child: child,
        ),
      ),
    );
  }
}
