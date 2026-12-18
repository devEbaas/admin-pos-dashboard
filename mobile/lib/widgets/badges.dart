import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Estado en pastilla con punto. Tonos: `accent`, `success`, `warning`, `danger`, `neutral`.
class StatusBadge extends StatelessWidget {
  const StatusBadge(
    this.label, {
    super.key,
    this.tone = 'neutral',
    this.dot = true,
  });
  final String label;
  final String tone;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final accent = AppPalette.of(context).accent;
    final (fg, bg) = switch (tone) {
      'success' => (
        AppColors.success,
        AppColors.success.withValues(alpha: 0.14),
      ),
      'danger' => (AppColors.danger, AppColors.danger.withValues(alpha: 0.14)),
      'warning' => (
        AppColors.warning,
        AppColors.warning.withValues(alpha: 0.14),
      ),
      'accent' => (accent, accent.withValues(alpha: 0.14)),
      _ => (AppColors.neutral, AppColors.border),
    };
    return AnimatedContainer(
      duration: Motion.of(context, Motion.tab),
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (dot)
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Etiqueta neutra (plataformas, edición, slug).
class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, this.mono = false});
  final String label;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          style: mono
              ? monoStyle(context, size: 11.5)
              : const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
        ),
      ),
    );
  }
}
