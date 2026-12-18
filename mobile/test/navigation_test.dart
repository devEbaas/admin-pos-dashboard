import 'package:admin_pos_mobile/app_model.dart';
import 'package:admin_pos_mobile/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final apps = fallbackApps();
  final pos = apps[0];
  final comanda = apps[1];
  final agro = apps[2];

  List<AppTab> tabs(Map<String, dynamic> app) =>
      tabsFor(app).map((t) => t.tab).toList();

  group('tabsFor', () {
    test('POS tiene los cinco tabs', () {
      expect(tabs(pos), AppTab.values);
    });

    test('Comanda tiene cinco tabs y Licencias sin Solicitudes', () {
      expect(tabs(comanda), AppTab.values);
      expect(tabsFor(comanda)[1].label, 'Negocios y cajas');
      expect(licenseSegmentsFor(comanda).map((s) => s.place), [
        'offline',
        'generate',
      ]);
    });

    test('Agro solo tiene Resumen y Más', () {
      expect(tabs(agro), [AppTab.overview, AppTab.more]);
      expect(licenseSegmentsFor(agro), isEmpty);
    });

    test('sin app quedan Resumen y Más', () {
      expect(tabs({}), [AppTab.overview, AppTab.more]);
    });
  });

  group('navegación del modelo', () {
    late AppModel model;

    setUp(() {
      model = AppModel()..apps = fallbackApps();
    });

    test('abrir una app empieza en Resumen', () {
      model.openApp('absolute-pos');
      expect(model.inApp, isTrue);
      expect(model.tab, AppTab.overview);
      expect(model.place.name, 'home');
    });

    test('cada tab conserva su pila', () {
      model.openApp('absolute-pos');
      model.selectTab(AppTab.businesses);
      model.push(const Place('business', id: 'b1'));
      model.selectTab(AppTab.leads);
      expect(model.place.name, 'demos');
      model.selectTab(AppTab.businesses);
      expect(model.place.name, 'business');
      expect(model.place.id, 'b1');
    });

    test('tocar el tab activo regresa a su raíz', () {
      model.openApp('absolute-pos');
      model.selectTab(AppTab.businesses);
      model.push(const Place('business', id: 'b1'));
      model.selectTab(AppTab.businesses);
      expect(model.place.name, 'businesses');
    });

    test('openPlace lleva al tab y segmento correctos', () {
      model.openApp('absolute-comanda');
      model.openPlace('comanda');
      expect(model.tab, AppTab.businesses);
      expect(model.place.name, 'comanda');

      model.openPlace('generate');
      expect(model.tab, AppTab.licenses);
      expect(model.currentLicenseSegment, 'generate');

      model.openPlace('licenses');
      expect(
        model.currentLicenseSegment,
        'offline',
        reason: 'Comanda no tiene Solicitudes',
      );

      model.openPlace('quotes');
      expect(model.tab, AppTab.more);
      expect(model.place.name, 'quotes');
    });

    test('atrás: detalle, luego Resumen, luego el hub', () {
      model.openApp('absolute-pos');
      model.openPlace('businesses');
      model.push(const Place('business', id: 'b1'));

      expect(model.back(), isTrue);
      expect(model.place.name, 'businesses');
      expect(model.back(), isTrue);
      expect(model.tab, AppTab.overview);
      expect(model.back(), isTrue);
      expect(model.inApp, isFalse);
      expect(model.place.name, 'hub');
      expect(model.back(), isFalse);
    });

    test('pantallas de plataforma desde el hub se apilan sin app', () {
      model.openPlace('settings');
      expect(model.inApp, isFalse);
      expect(model.place.name, 'settings');
      expect(model.back(), isTrue);
      expect(model.place.name, 'hub');
    });
  });
}
