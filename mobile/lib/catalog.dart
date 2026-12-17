import 'format.dart';

class Section {
  const Section(this.key, this.label, this.group, this.place);
  final String key;
  final String label;
  final String? group;
  final String place;
}

const sections = <String, Section>{
  'overview': Section('overview', 'Resumen', null, 'home'),
  'businesses': Section('businesses', 'Negocios', 'Clientes', 'businesses'),
  'comanda-businesses': Section(
    'comanda-businesses',
    'Negocios y cajas',
    'Clientes',
    'comanda',
  ),
  'license-requests': Section(
    'license-requests',
    'Solicitudes de licencia',
    'Licencias',
    'licenses',
  ),
  'offline-licenses': Section(
    'offline-licenses',
    'Licencias offline',
    'Licencias',
    'offline',
  ),
  'generate-key': Section(
    'generate-key',
    'Generar clave',
    'Licencias',
    'generate',
  ),
  'demo-requests': Section(
    'demo-requests',
    'Solicitudes de demo',
    'Comercial',
    'demos',
  ),
  'metrics': Section('metrics', 'Métricas', 'Reportes', 'metrics'),
};

const platformPlaces = <(String, String)>[
  ('quotes', 'Cotizaciones web'),
  ('admins', 'Administradores'),
  ('settings', 'Configuración'),
];

List<Json> fallbackApps() => [
  {
    'slug': 'absolute-pos',
    'name': 'Absolute POS',
    'tagline': 'Punto de venta · escritorio y móvil',
    'letter': 'P',
    'accent': '#4d9cff',
    'platforms': ['Escritorio', 'Móvil', 'Nube'],
    'sections': [
      'overview',
      'businesses',
      'license-requests',
      'offline-licenses',
      'generate-key',
      'demo-requests',
      'metrics',
    ],
  },
  {
    'slug': 'absolute-comanda',
    'name': 'Absolute Comanda',
    'tagline': 'Pizzería · caja y comanderas',
    'letter': 'C',
    'accent': '#b48cff',
    'platforms': ['Windows', 'Android', 'Offline'],
    'sections': [
      'overview',
      'comanda-businesses',
      'offline-licenses',
      'generate-key',
      'demo-requests',
    ],
  },
  {
    'slug': 'absolute-agro',
    'name': 'Absolute Agro',
    'tagline': 'Ganadería · Android',
    'letter': 'A',
    'accent': '#e0a63a',
    'platforms': ['Android', 'Offline'],
    'sections': ['overview'],
  },
];

String editionLabel(dynamic edition, Json? app) {
  if (app != null &&
      text(app['slug']).isNotEmpty &&
      text(app['slug']) != 'absolute-pos') {
    return text(app['name'], text(edition));
  }
  return switch (edition) {
    'offline' => 'Absolute POS Offline',
    'cloud' => 'Absolute POS Cloud',
    'tablet' => 'Absolute POS Tablet',
    _ => text(edition, '—'),
  };
}
