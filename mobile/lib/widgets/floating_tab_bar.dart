import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../navigation/app_tabs.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

/// Barra flotante (variante D): burbuja con la letra de la app, que vuelve a
/// "Todas las apps", y una cápsula de vidrio con un ícono por tab.
class FloatingTabBar extends StatelessWidget {
  const FloatingTabBar({
    super.key,
    required this.tabs,
    required this.current,
    required this.onSelect,
    required this.letter,
    required this.appName,
    required this.onApp,
  });

  final List<TabSpec> tabs;
  final AppTab current;
  final ValueChanged<AppTab> onSelect;
  final String letter;
  final String appName;
  final VoidCallback onApp;

  static const height = 60.0;
  static const gap = 20.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: IgnorePointer(child: _Fade())),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: gap),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: RepaintBoundary(
              child: SizedBox(
                height: height,
                child: Row(
                  spacing: 10,
                  children: [
                    _AppBubble(letter: letter, appName: appName, onTap: onApp),
                    Expanded(
                      child: _Glass(
                        child: Row(
                          children: [
                            for (final spec in tabs)
                              Expanded(
                                child: _TabButton(
                                  spec: spec,
                                  active: spec.tab == current,
                                  onTap: () {
                                    if (spec.tab != current) {
                                      HapticFeedback.selectionClick();
                                    }
                                    onSelect(spec.tab);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Degradado del fondo bajo la barra, para que el contenido se funda al pasar.
class _Fade extends StatelessWidget {
  const _Fade();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background.withValues(alpha: 0),
            AppColors.background.withValues(alpha: 0.92),
          ],
          stops: const [0, 0.6],
        ),
      ),
    );
  }
}

class _Glass extends StatelessWidget {
  const _Glass({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(FloatingTabBar.height / 2);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 40,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.glass,
              borderRadius: radius,
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _AppBubble extends StatelessWidget {
  const _AppBubble({
    required this.letter,
    required this.appName,
    required this.onTap,
  });
  final String letter;
  final String appName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Tooltip(
      message: 'Cambiar de app',
      child: Pressable(
        onTap: onTap,
        scale: 0.9,
        semanticLabel: '$appName. Cambiar de app',
        child: SizedBox.square(
          dimension: FloatingTabBar.height,
          child: _Glass(
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: AnimatedContainer(
                duration: Motion.of(context, Motion.indicator),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.tint,
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.ring),
                ),
                child: Text(
                  letter,
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    color: palette.accent,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.spec,
    required this.active,
    required this.onTap,
  });
  final TabSpec spec;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final duration = Motion.of(context, Motion.indicator);
    return Tooltip(
      message: spec.label,
      child: Pressable(
        onTap: onTap,
        scale: 0.88,
        selected: active,
        semanticLabel: spec.label,
        child: SizedBox(
          height: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              TweenAnimationBuilder<double>(
                key: ValueKey(active),
                tween: Tween(begin: active ? 0.72 : 1, end: 1),
                duration: duration,
                curve: Motion.spring,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: AnimatedSwitcher(
                  duration: Motion.of(context, Motion.tab),
                  child: Icon(
                    active ? spec.activeIcon : spec.icon,
                    key: ValueKey(active),
                    size: 23,
                    color: active ? palette.accent : AppColors.textMuted,
                  ),
                ),
              ),
              Positioned(
                bottom: 6,
                child: AnimatedScale(
                  scale: active ? 1 : 0,
                  duration: duration,
                  curve: Motion.spring,
                  child: Container(
                    width: 16,
                    height: 3,
                    decoration: BoxDecoration(
                      color: palette.accent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
