import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';

/// Superficie base: fondo, borde y radio de la app.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.tinted = false,
    this.margin = EdgeInsets.zero,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  /// Fondo teñido del acento, para lo que pide atención.
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final card = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: tinted ? palette.tint : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: tinted ? palette.ring : AppColors.border),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return Pressable(onTap: onTap, child: card);
  }
}

/// Tarjeta de lista: columna de hijos con separación.
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.children, this.onTap});
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: children,
      ),
    );
  }
}

/// Cifra grande con su etiqueta.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.onTap,
    this.highlight = false,
    this.caption,
  });

  final String label;
  final String value;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool highlight;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      tinted: highlight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 22,
              color: highlight ? palette.accent : AppColors.textMuted,
            ),
            const SizedBox(height: 14),
          ],
          Text(
            value,
            style: theme.displaySmall?.copyWith(fontSize: 36, height: 1),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: theme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 4),
            Text(caption!, style: theme.bodySmall),
          ],
        ],
      ),
    );
  }
}

/// Grupo de filas dentro de una sola tarjeta, con divisores.
class ListGroup extends StatelessWidget {
  const ListGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: AppColors.divider),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Fila de un [ListGroup]: ícono o mosaico, título, subtítulo y final.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailing,
    this.onTap,
    this.danger = false,
    this.chevron = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final color = danger ? AppColors.danger : AppColors.text;
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        spacing: 14,
        children: [
          ?leading,
          if (leading == null && icon != null)
            Icon(
              icon,
              size: 21,
              color: danger ? AppColors.danger : AppColors.textSecondary,
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.titleSmall?.copyWith(color: color, fontSize: 15),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(subtitle!, style: theme.bodySmall),
                ],
              ],
            ),
          ),
          ?trailing,
          if (chevron)
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
    if (onTap == null) return row;
    return Pressable(onTap: onTap, scale: 0.985, child: row);
  }
}

/// Cuadro con iniciales o letra, teñido del acento o neutro.
class LetterTile extends StatelessWidget {
  const LetterTile(
    this.letters, {
    super.key,
    this.size = 42,
    this.accent,
    this.round = false,
  });
  final String letters;
  final double size;
  final Color? accent;
  final bool round;

  /// Dos iniciales de un nombre ("Abarrotes Lupita" → "AL").
  static String initials(String name) {
    final words = name
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2)
        .toList();
    final source = words.isEmpty ? name.split(RegExp(r'\s+')) : words;
    return source
        .take(2)
        .map((w) => w.isEmpty ? '' : w[0])
        .join()
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final color = accent;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color == null
            ? AppColors.surfaceRaised
            : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(round ? size / 2 : size * 0.31),
        border: color == null
            ? null
            : Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Text(
        letters,
        style: TextStyle(
          fontFamily: AppFonts.display,
          fontWeight: FontWeight.w700,
          fontSize: size * (letters.length > 1 ? 0.34 : 0.46),
          color: color ?? AppColors.text,
        ),
      ),
    );
  }
}
