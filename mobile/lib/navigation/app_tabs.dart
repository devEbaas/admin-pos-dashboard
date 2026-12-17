import 'package:flutter/material.dart';

import '../format.dart';

/// Destinos de la barra flotante dentro de una app.
enum AppTab { overview, businesses, licenses, leads, more }

class TabSpec {
  const TabSpec(this.tab, this.label, this.icon, this.activeIcon);
  final AppTab tab;
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Segmentos del tab Licencias. El valor es el nombre de lugar que ya usa el modelo.
class LicenseSegment {
  const LicenseSegment(this.place, this.label);
  final String place;
  final String label;
}

/// Tabs que le tocan a una app según sus `sections`. Resumen y Más siempre están.
List<TabSpec> tabsFor(Json? app) {
  final sections = asListOfStrings(app?['sections']).toSet();
  final comanda = sections.contains('comanda-businesses');
  return [
    const TabSpec(
      AppTab.overview,
      'Resumen',
      Icons.grid_view_outlined,
      Icons.grid_view_rounded,
    ),
    if (sections.contains('businesses') || comanda)
      TabSpec(
        AppTab.businesses,
        comanda ? 'Negocios y cajas' : 'Negocios',
        Icons.storefront_outlined,
        Icons.storefront_rounded,
      ),
    if (licenseSegmentsFor(app).isNotEmpty)
      const TabSpec(
        AppTab.licenses,
        'Licencias',
        Icons.key_outlined,
        Icons.key_rounded,
      ),
    if (sections.contains('demo-requests'))
      const TabSpec(
        AppTab.leads,
        'Leads',
        Icons.inbox_outlined,
        Icons.inbox_rounded,
      ),
    const TabSpec(
      AppTab.more,
      'Más',
      Icons.more_horiz_rounded,
      Icons.more_horiz_rounded,
    ),
  ];
}

List<LicenseSegment> licenseSegmentsFor(Json? app) {
  final sections = asListOfStrings(app?['sections']).toSet();
  return [
    if (sections.contains('license-requests'))
      const LicenseSegment('licenses', 'Solicitudes'),
    if (sections.contains('offline-licenses'))
      const LicenseSegment('offline', 'Offline'),
    if (sections.contains('generate-key'))
      const LicenseSegment('generate', 'Generar'),
  ];
}

/// A qué tab lleva un lugar, o null si el lugar se apila sobre Más (o es de plataforma).
AppTab? tabForPlace(String name) => switch (name) {
  'home' => AppTab.overview,
  'businesses' || 'comanda' => AppTab.businesses,
  'licenses' || 'offline' || 'generate' => AppTab.licenses,
  'demos' => AppTab.leads,
  _ => null,
};
