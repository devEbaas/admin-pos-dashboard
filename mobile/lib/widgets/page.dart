import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Cuerpo desplazable de una pantalla, con "tirar para recargar".
/// Deja espacio abajo para la barra flotante (llega como padding del [MediaQuery]).
class PageScroll extends StatelessWidget {
  const PageScroll({
    super.key,
    required this.onRefresh,
    required this.children,
    this.header,
  });
  final Future<void> Function() onRefresh;
  final List<Widget> children;

  /// Título grande opcional, antes de [children].
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppPalette.of(context).accent,
      backgroundColor: AppColors.surfaceRaised,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(20, 8, 20, insets.bottom + 28),
        children: [?header, ...children],
      ),
    );
  }
}
