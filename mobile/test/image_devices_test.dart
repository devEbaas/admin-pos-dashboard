import 'package:admin_pos_mobile/app_model.dart';
import 'package:admin_pos_mobile/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Terminales de imágenes se abre en Más dentro de Absolute POS', () {
    final model = AppModel()..apps = fallbackApps();
    model.openApp('absolute-pos');
    model.openPlace('imageDevices');
    expect(model.tab, AppTab.more);
    expect(model.place.name, 'imageDevices');
    expect(model.titleFor(model.place), 'Terminales de imágenes');
  });
}
