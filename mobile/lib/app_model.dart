import 'package:flutter/widgets.dart';

import 'catalog.dart';
import 'format.dart';
import 'navigation/app_tabs.dart';
import 'session.dart';

export 'navigation/app_tabs.dart';

class Place {
  const Place(this.name, {this.id, this.app, this.title, this.phone});
  final String name;
  final String? id;

  /// Slug de la app dueña del [id] (p. ej. pagos de un negocio de Comanda).
  final String? app;

  /// Nombre a mostrar mientras carga (p. ej. el del negocio).
  final String? title;

  /// Teléfono sugerido para prellenar formularios.
  final String? phone;
}

class AppModel extends ChangeNotifier {
  AppModel() {
    session = Session(onUnauthorized: _onUnauthorized);
  }

  late final Session session;
  bool ready = false;
  bool locked = false;
  bool forcePassword = false;
  bool biometrics = false;
  int lockGeneration = 0;
  String appsError = '';
  bool appsLoaded = false;
  List<Json> apps = [];
  Json platform = {};
  String? appSlug;
  bool _unauthorized = false;

  Json? get currentApp {
    for (final app in apps) {
      if (app['slug'] == appSlug) return app;
    }
    return null;
  }

  Future<void> boot() async {
    await session.load();
    biometrics = await session.biometricsAvailable();
    if (session.hasToken && biometrics) {
      locked = true;
      lockGeneration++;
    }
    ready = true;
    notifyListeners();
    if (session.hasToken) await refreshApps();
  }

  void lockIfNeeded() {
    if (!session.hasToken || !biometrics || forcePassword || locked) return;
    locked = true;
    lockGeneration++;
    notifyListeners();
  }

  void unlock() {
    locked = false;
    forcePassword = false;
    notifyListeners();
  }

  void askPassword() {
    forcePassword = true;
    notifyListeners();
  }

  void cancelPassword() {
    forcePassword = false;
    notifyListeners();
  }

  Future<void> login(String identifier, String password, String base) async {
    _unauthorized = false;
    await session.login(identifier, password, base);
    biometrics = await session.biometricsAvailable();
    forcePassword = false;
    locked = false;
    notifyListeners();
    await refreshApps();
  }

  Future<void> logout() async {
    await session.logout();
    _resetNav();
    locked = false;
    forcePassword = false;
    notifyListeners();
  }

  void _onUnauthorized() {
    if (_unauthorized || !session.hasToken) return;
    _unauthorized = true;
    session.token = null;
    session.admin = null;
    session.storage.delete(key: 'token');
    session.storage.delete(key: 'admin');
    _resetNav();
    locked = false;
    forcePassword = false;
    notifyListeners();
  }

  void _resetNav() {
    appSlug = null;
    appsLoaded = false;
    _platformStack.clear();
    _resetTabs();
  }

  void _resetTabs() {
    tab = AppTab.overview;
    licenseSegment = null;
    for (final stack in _tabStacks.values) {
      stack.clear();
    }
  }

  Future<void> refreshApps() async {
    try {
      final data = asJson(await session.api.get('/admin/apps'));
      apps = asList(data['apps']);
      platform = asJson(data['platform']);
      appsError = '';
    } catch (err) {
      if (apps.isEmpty) apps = fallbackApps();
      appsError = '$err';
    }
    appsLoaded = true;
    notifyListeners();
  }

  // ---------------------------------------------------------------- navegación
  //
  // Sin app elegida se ve el hub; encima se apilan las pantallas de plataforma
  // (Cotizaciones, Administradores, Configuración).
  // Con app elegida manda la barra flotante: un tab activo y, por tab, una pila
  // de detalles encima de su pantalla raíz. Cada tab recuerda dónde se quedó.

  /// Tab activo dentro de la app.
  AppTab tab = AppTab.overview;

  /// Segmento elegido en el tab Licencias (`licenses`, `offline` o `generate`).
  String? licenseSegment;

  final List<Place> _platformStack = [];
  final Map<AppTab, List<Place>> _tabStacks = {
    for (final t in AppTab.values) t: <Place>[],
  };

  bool get inApp => appSlug != null;

  /// Tabs de la app actual.
  List<TabSpec> get tabs => tabsFor(currentApp);

  /// Detalles apilados en el contexto actual (tab activo, o plataforma en el hub).
  List<Place> get stack => inApp ? _tabStacks[tab]! : _platformStack;

  List<Place> stackFor(AppTab t) => _tabStacks[t]!;

  /// Lugar visible: el último detalle apilado o la raíz del contexto.
  Place get place {
    if (stack.isNotEmpty) return stack.last;
    if (!inApp) return const Place('hub');
    return Place(switch (tab) {
      AppTab.overview => 'home',
      AppTab.businesses => _businessesPlace,
      AppTab.licenses => currentLicenseSegment ?? 'licenses',
      AppTab.leads => 'demos',
      AppTab.more => 'more',
    });
  }

  String get _businessesPlace =>
      asListOfStrings(currentApp?['sections']).contains('comanda-businesses')
      ? 'comanda'
      : 'businesses';

  /// Segmento de Licencias vigente para la app actual (el elegido, o el primero que tenga).
  String? get currentLicenseSegment {
    final segments = licenseSegmentsFor(currentApp)
        .map((s) => s.place)
        .toList();
    if (segments.isEmpty) return null;
    return segments.contains(licenseSegment) ? licenseSegment : segments.first;
  }

  void openApp(String slug) {
    appSlug = slug;
    _platformStack.clear();
    _resetTabs();
    notifyListeners();
  }

  /// Cambia de tab. Tocar el tab activo regresa a su raíz.
  void selectTab(AppTab next) {
    if (next == tab) {
      _tabStacks[tab]!.clear();
    } else {
      tab = next;
    }
    notifyListeners();
  }

  void selectLicenseSegment(String segment) {
    licenseSegment = segment;
    notifyListeners();
  }

  /// Abre un lugar por nombre desde cualquier parte (enlaces de Resumen, del hub o de pruebas).
  void openPlace(String name) {
    if (name == 'hub') {
      appSlug = null;
      _platformStack.clear();
    } else if (name == 'more') {
      tab = AppTab.more;
      _tabStacks[AppTab.more]!.clear();
    } else if (tabForPlace(name) case final target?) {
      if (!inApp) appSlug = apps.isNotEmpty ? text(apps.first['slug']) : null;
      tab = target;
      _tabStacks[target]!.clear();
      if (target == AppTab.licenses) licenseSegment = name;
    } else if (inApp) {
      tab = AppTab.more;
      _tabStacks[AppTab.more]!
        ..clear()
        ..add(Place(name));
    } else {
      _platformStack
        ..clear()
        ..add(Place(name));
    }
    notifyListeners();
  }

  void push(Place place) {
    stack.add(place);
    notifyListeners();
  }

  /// Un paso atrás. Devuelve false cuando ya no hay a dónde volver (hub sin nada apilado).
  bool back() {
    if (stack.isNotEmpty) {
      stack.removeLast();
    } else if (inApp && tab != AppTab.overview) {
      tab = AppTab.overview;
    } else if (inApp) {
      appSlug = null;
    } else {
      return false;
    }
    notifyListeners();
    return true;
  }

  void pop() => back();

  bool get canGoBack => stack.isNotEmpty || inApp;

  String titleFor(Place place) {
    return switch (place.name) {
      'hub' => 'Todas las apps',
      'home' => 'Resumen',
      'more' => 'Más',
      'businesses' => 'Negocios',
      'business' => 'Negocio',
      'comanda' => 'Negocios y cajas',
      'comandaBusiness' => 'Negocio',
      'licenses' || 'offline' || 'generate' => 'Licencias',
      'demos' => 'Leads',
      'quotes' => 'Cotizaciones web',
      'metrics' => 'Métricas',
      'admins' => 'Administradores',
      'imageDevices' => 'Terminales de imágenes',
      'settings' => 'Configuración',
      _ => 'Absolute Admin',
    };
  }

  Future<void> saveProfile(String name, String email) async {
    final body = <String, String>{'name': name.trim()};
    if (email.trim().isNotEmpty) body['email'] = email.trim();
    final updated = asJson(
      await session.api.send(
        '/platform-admins/me',
        method: 'PATCH',
        body: body,
      ),
    );
    session.admin = {...?session.admin, ...updated};
    await session.persistAdmin();
    notifyListeners();
  }
}
