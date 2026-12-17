import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'brand_mark.dart';
import 'cards.dart';
import 'pressable.dart';

/// Encabezado de las pantallas raíz dentro de una app: chip con la app actual.
class AppChipHeader extends StatelessWidget {
  const AppChipHeader({
    super.key,
    required this.letter,
    required this.name,
    required this.onTap,
  });
  final String letter;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return _HeaderBar(
      children: [
        Pressable(
          onTap: onTap,
          semanticLabel: '$name. Cambiar de app',
          child: Container(
            height: 44,
            padding: const EdgeInsets.fromLTRB(6, 0, 12, 0),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                LetterTile(
                  letter,
                  size: 32,
                  accent: palette.accent,
                  round: true,
                ),
                Text(name, style: Theme.of(context).textTheme.titleSmall),
                const Icon(
                  Icons.unfold_more_rounded,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Encabezado del hub: marca y nombre de la consola.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, this.trailing});
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return _HeaderBar(
      children: [
        const BrandMark(size: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Absolute Admin',
                style: theme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text('Consola de plataforma', style: theme.bodySmall),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Encabezado de un detalle: volver y título.
class BackHeader extends StatelessWidget {
  const BackHeader({super.key, required this.title, required this.onBack});
  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return _HeaderBar(
      children: [
        Tooltip(
          message: 'Volver',
          child: Pressable(
            onTap: onBack,
            scale: 0.9,
            semanticLabel: 'Volver',
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 21,
                color: AppColors.text,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
      child: SizedBox(height: 48, child: Row(children: children)),
    );
  }
}
