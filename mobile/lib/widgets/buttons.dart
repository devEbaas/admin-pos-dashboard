import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';

/// Botón relleno con el acento. Con [loading] muestra un indicador y se desactiva.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
    this.label, {
    super.key,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.compact = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return _ButtonShell(
      onPressed: loading ? null : onPressed,
      expand: expand,
      compact: compact,
      background: palette.accent,
      foreground: palette.onAccent,
      icon: icon,
      label: label,
      loading: loading,
    );
  }
}

/// Botón secundario: superficie elevada con borde.
class GhostButton extends StatelessWidget {
  const GhostButton(
    this.label, {
    super.key,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.compact = false,
    this.danger = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final bool compact;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return _ButtonShell(
      onPressed: loading ? null : onPressed,
      expand: expand,
      compact: compact,
      background: AppColors.surfaceRaised,
      foreground: danger ? AppColors.danger : AppColors.text,
      border: AppColors.borderStrong,
      icon: icon,
      label: label,
      loading: loading,
    );
  }
}

class _ButtonShell extends StatelessWidget {
  const _ButtonShell({
    required this.onPressed,
    required this.expand,
    required this.compact,
    required this.background,
    required this.foreground,
    required this.label,
    required this.loading,
    this.border,
    this.icon,
  });

  final VoidCallback? onPressed;
  final bool expand;
  final bool compact;
  final Color background;
  final Color foreground;
  final Color? border;
  final IconData? icon;
  final String label;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null && !loading;
    final height = compact ? 38.0 : 48.0;
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        if (loading)
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: foreground,
            ),
          )
        else if (icon != null)
          Icon(icon, size: compact ? 17 : 19, color: foreground),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: foreground,
              fontWeight: FontWeight.w600,
              fontSize: compact ? 13 : 14.5,
            ),
          ),
        ),
      ],
    );
    return Pressable(
      onTap: onPressed,
      semanticLabel: label,
      child: AnimatedOpacity(
        opacity: disabled ? 0.45 : 1,
        duration: Motion.of(context, Motion.fast),
        child: Container(
          height: height,
          constraints: const BoxConstraints(minWidth: 44),
          padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 18),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(
              compact ? AppRadius.sm : AppRadius.md,
            ),
            border: border == null ? null : Border.all(color: border!),
          ),
          child: ExcludeSemantics(child: content),
        ),
      ),
    );
  }
}

/// Botón redondo de solo ícono, con punto de aviso opcional.
class IconCircleButton extends StatelessWidget {
  const IconCircleButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.dot = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Tooltip(
      message: label,
      child: Pressable(
        onTap: onPressed,
        semanticLabel: label,
        scale: 0.92,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 21, color: AppColors.text),
              if (dot)
                Positioned(
                  top: 10,
                  right: 11,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: palette.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 2),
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
