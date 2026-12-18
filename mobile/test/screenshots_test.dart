import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:admin_pos_mobile/app_model.dart';
import 'package:admin_pos_mobile/catalog.dart';
import 'package:admin_pos_mobile/screens/lock.dart';
import 'package:admin_pos_mobile/screens/login.dart';
import 'package:admin_pos_mobile/screens/shell.dart';
import 'package:admin_pos_mobile/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capturas de las pantallas', (tester) async {
    final previous = HttpOverrides.current;
    HttpOverrides.global = _ApiOverrides();
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'dev.flutter.pigeon.local_auth_android.LocalAuthApi.authenticate',
      (_) => Completer<ByteData?>().future,
    );
    addTearDown(() {
      HttpOverrides.global = previous;
      tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'dev.flutter.pigeon.local_auth_android.LocalAuthApi.authenticate',
        null,
      );
    });

    final dir = Directory('screenshots');
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    dir.createSync();

    await _loadFonts();
    final model = _model();
    await _size(tester, 1400);
    await tester.pumpWidget(_Host(model));
    await _shot(tester, '01-login');

    model.session.token = 'token';
    model.session.apiBaseSaved = true;
    model.forcePassword = true;
    model.notifyListeners();
    await tester.pump();
    await _shot(tester, '02-login-contrasena');

    model.forcePassword = false;
    model.locked = true;
    model.notifyListeners();
    await tester.pump();
    await _shot(tester, '03-bloqueo');

    model.locked = false;
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    await _shot(tester, '04-hub');

    model.openApp('absolute-pos');
    model.openPlace('more');
    await tester.pump();
    expect(find.text('Cerrar sesión'), findsOneWidget);
    await _shot(tester, '05-mas');

    model.openApp('absolute-pos');
    model.notifyListeners();
    await tester.pump();
    await _shot(tester, '06-resumen-pos');

    model.openApp('absolute-comanda');
    model.notifyListeners();
    await tester.pump();
    await _shot(tester, '07-resumen-comanda');

    model.openApp('absolute-agro');
    model.notifyListeners();
    await tester.pump();
    await _shot(tester, '08-resumen-agro');

    model.openApp('absolute-pos');
    model.openPlace('businesses');
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    await _shot(tester, '09-negocios');

    await tester.ensureVisible(find.text('Nueva tienda'));
    await tester.tap(find.text('Nueva tienda'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Nombre del dueño'), findsOneWidget);
    await _shot(tester, '10-nueva-tienda');
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(milliseconds: 400));

    await _size(tester, 1500);
    model.push(const Place('business', id: 'biz-cafe-la-esquina-0001'));
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    await _shot(tester, '11-negocio-pairing');

    await tester.tap(find.text('Generar código'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await _shot(tester, '12-negocio-qr');

    await tester.tap(find.text('Usuarios'));
    await tester.pump(const Duration(milliseconds: 400));
    await _shot(tester, '13-negocio-usuarios');

    await tester.tap(find.text('Licencias'));
    await tester.pump(const Duration(milliseconds: 400));
    await _shot(tester, '14-negocio-licencias');

    model.openApp('absolute-comanda');
    model.openPlace('comanda');
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    await _shot(tester, '15-comanda-negocios');

    model.push(const Place('comandaBusiness', id: 'biz-pizzeria-centro-0001'));
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    await _shot(tester, '16-comanda-detalle');

    await tester.tap(find.text('Generar código para otra caja'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.ensureVisible(find.text('Generar'));
    await tester.pump();
    await tester.tap(find.text('Generar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await _shot(tester, '17-comanda-codigo');
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(milliseconds: 400));

    await _size(tester, 1400);
    model.openApp('absolute-pos');
    model.openPlace('licenses');
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    await _shot(tester, '18-solicitudes-licencia');

    model.openPlace('offline');
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    await _shot(tester, '19-licencias-offline');

    model.openPlace('generate');
    model.notifyListeners();
    await tester.pump();
    await tester.enterText(
      find.byType(TextField),
      'A1B2C3D4E5F60718293A4B5C6D7E8F90',
    );
    await tester.pump();
    await tester.tap(find.text('Generar clave'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await _shot(tester, '20-generar-clave');

    model.openPlace('demos');
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    await _shot(tester, '21-demos');

    model.openPlace('quotes');
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    await _shot(tester, '22-cotizaciones');

    await _size(tester, 844);
    await tester.tap(find.text('Ana García'));
    await tester.pump(const Duration(milliseconds: 400));
    await _loaded(tester);
    await _shot(tester, '23-cotizacion-detalle');
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(milliseconds: 400));

    await _size(tester, 1400);
    model.openPlace('metrics');
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    await _shot(tester, '24-metricas');

    model.openPlace('admins');
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    await _shot(tester, '25-administradores');

    model.openPlace('settings');
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    await _shot(tester, '26-configuracion');

    await _size(tester, 1400);
    model.openApp('absolute-pos');
    model.openPlace('businesses');
    model.push(
      const Place(
        'billing',
        id: 'biz-cafe-la-esquina-0001',
        app: 'absolute-pos',
        title: 'Café La Esquina',
        phone: '9991112233',
      ),
    );
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    expect(find.text('Registrar pago'), findsOneWidget);
    await _shot(tester, '27-pagos');

    await tester.tap(find.text('Registrar pago'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Guardar pago'), findsOneWidget);
    await _shot(tester, '28-registrar-pago');
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Recordar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Abrir WhatsApp'), findsOneWidget);
    await _shot(tester, '29-recordatorio');
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Editar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Guardar plan'), findsOneWidget);
    await _shot(tester, '30-plan-pago');
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(milliseconds: 400));

    model.openApp('absolute-comanda');
    model.openPlace('comanda');
    model.push(
      const Place(
        'billing',
        id: 'biz-pizzeria-centro-0001',
        app: 'absolute-comanda',
        title: 'Pizzería Centro',
      ),
    );
    model.notifyListeners();
    await tester.pump();
    await _loaded(tester);
    expect(find.text('Configurar plan de pago'), findsWidgets);
    await _shot(tester, '31-pagos-sin-plan');

    // Flujo real: detalle → tarjeta Pagos → configurar → guardar (con teclado).
    model.back();
    model.push(const Place('comandaBusiness', id: 'biz-pizzeria-centro-0001'));
    model.notifyListeners();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await _loaded(tester);
    await tester.tap(find.text('Pagos').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await _loaded(tester);
    await tester.tap(find.text('Configurar plan de pago').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    tester.view.viewInsets = const FakeViewPadding(bottom: 800);
    await tester.enterText(find.byType(TextField).first, '300');
    await tester.pump(const Duration(milliseconds: 300));
    tester.view.resetViewInsets();
    // La pantalla de abajo se vuelve a montar con la hoja abierta (como tras el
    // bloqueo): la nueva instancia también debe enterarse del guardado.
    model.back();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    model.push(
      const Place(
        'billing',
        id: 'biz-pizzeria-centro-0001',
        app: 'absolute-comanda',
        title: 'Pizzería Centro',
      ),
    );
    model.notifyListeners();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.ensureVisible(find.text('Guardar plan'));
    await tester.tap(find.text('Guardar plan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await _loaded(tester);
    expect(find.text('Guardar plan'), findsNothing);
    expect(find.text('Registrar pago'), findsWidgets);
    await _shot(tester, '32-plan-guardado');

    // Al volver, la tarjeta del detalle ya muestra el plan.
    model.back();
    model.notifyListeners();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await _loaded(tester);
    expect(find.textContaining('Sin plan'), findsNothing);
    await _shot(tester, '33-detalle-con-plan');

    expect(
      Directory('screenshots').listSync().length,
      greaterThanOrEqualTo(33),
    );
  }, timeout: const Timeout(Duration(minutes: 2)));
}

class _Host extends StatelessWidget {
  const _Host(this.model);
  final AppModel model;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      model: model,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: ListenableBuilder(
          listenable: model,
          builder: (context, _) {
            return RepaintBoundary(key: const Key('shot'), child: _page(model));
          },
        ),
      ),
    );
  }

  Widget _page(AppModel model) {
    if (!model.ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!model.session.hasToken || model.forcePassword) {
      return const LoginScreen();
    }
    if (model.locked) return const LockScreen();
    return const Shell();
  }
}

AppModel _model() {
  final model = AppModel();
  model.ready = true;
  model.biometrics = true;
  model.appsLoaded = true;
  model.session.admin = {
    'name': 'Eduardo',
    'username': 'eduardo',
    'email': 'eduardo@absolutesystems.dev',
  };
  model.session.apiBase = 'https://api-pos.absolutesystems.dev';
  final apps = fallbackApps();
  apps[0]['stats'] = {
    'businesses': 12,
    'activeLicenses': 28,
    'licensesToApprove': 3,
    'leadsToContact': 2,
    'pending': 5,
  };
  apps[1]['stats'] = {
    'businesses': 4,
    'activeLicenses': 4,
    'licensesToApprove': 1,
    'leadsToContact': 1,
    'pending': 1,
  };
  apps[2]['stats'] = {
    'businesses': null,
    'activeLicenses': null,
    'licensesToApprove': null,
    'leadsToContact': null,
    'pending': 0,
  };
  model.apps = apps;
  model.platform = {'webQuotesToContact': 2};
  return model;
}

/// Carga las fuentes del bundle (las de la app y los íconos) para que las capturas muestren texto real.
Future<void> _loadFonts() async {
  final manifest = jsonDecode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(entry['family'] as String);
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

Future<void> _size(WidgetTester tester, double height) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(390, height);
  await tester.pump();
}

Future<void> _loaded(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (find.byType(CircularProgressIndicator).evaluate().isEmpty) return;
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  // Deja terminar transiciones y entradas escalonadas antes de capturar.
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  RenderObject renderObject = tester.renderObject(find.byType(MaterialApp));
  while (!renderObject.isRepaintBoundary) {
    renderObject = renderObject.parent!;
  }
  final layer = renderObject.debugLayer! as OffsetLayer;
  await tester.runAsync(() async {
    final image = await layer.toImage(renderObject.paintBounds, pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('screenshots/$name.png')
        .writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}

class _ApiOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client();
}

class _Client extends Fake implements HttpClient {
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _Request(method, url);

  @override
  void close({bool force = false}) {}
}

class _Request extends Fake implements HttpClientRequest {
  _Request(this.method, this.uri);
  @override
  final String method;
  @override
  final Uri uri;
  @override
  final _Headers headers = _Headers();

  @override
  bool followRedirects = true;
  @override
  int maxRedirects = 5;
  @override
  bool persistentConnection = true;
  @override
  int contentLength = -1;

  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.drain();

  @override
  Future<HttpClientResponse> close() async {
    final routed = _route(method, uri);
    return _Response(utf8.encode(jsonEncode(routed.$2)), routed.$1);
  }

  @override
  void abort([Object? exception, StackTrace? stackTrace]) {}
}

class _Response extends Fake implements HttpClientResponse {
  _Response(this.bytes, this.statusCode);
  final List<int> bytes;
  @override
  final int statusCode;
  final _Headers _headers = _Headers()..set('content-type', 'application/json');

  @override
  int get contentLength => bytes.length;
  @override
  HttpHeaders get headers => _headers;
  @override
  List<RedirectInfo> get redirects => const [];
  @override
  bool get isRedirect => false;
  @override
  bool get persistentConnection => false;
  @override
  String get reasonPhrase => 'OK';

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(bytes).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

class _Headers extends Fake implements HttpHeaders {
  final map = <String, List<String>>{};

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    map[name.toLowerCase()] = ['$value'];
  }

  @override
  void forEach(void Function(String name, List<String> values) action) {
    map.forEach(action);
  }
}

(int, Object) _route(String method, Uri uri) {
  final path = uri.path;
  final now = DateTime.now();
  String ago(Duration d) => now.subtract(d).toIso8601String();
  String ahead(Duration d) => now.add(d).toIso8601String();

  if (path.startsWith('/admin/billing/accounts/absolute-pos/') &&
      method == 'GET') {
    return (200, _billingAccount);
  }
  if (path.startsWith('/admin/billing/accounts/') &&
      path.endsWith('/plan') &&
      method == 'PUT') {
    _planSaved = true;
    return (
      200,
      {
        ..._billingAccount,
        'app': 'absolute-comanda',
        'businessId': 'biz-pizzeria-centro-0001',
        'payments': [],
      },
    );
  }
  if (path.startsWith('/admin/billing/accounts/') &&
      method == 'GET' &&
      _planSaved) {
    return (
      200,
      {
        ..._billingAccount,
        'app': 'absolute-comanda',
        'businessId': 'biz-pizzeria-centro-0001',
        'payments': [],
      },
    );
  }
  if (path.startsWith('/admin/billing/accounts/') && method == 'GET') {
    return (
      200,
      {
        'app': 'absolute-comanda',
        'businessId': 'biz-pizzeria-centro-0001',
        'plan': null,
        'status': {'status': 'no_plan', 'today': '2026-12-18'},
        'suggestedPayment': null,
        'payments': [],
      },
    );
  }
  if (path == '/admin/businesses' && method == 'GET') {
    return (
      200,
      [
        {
          'id': 'biz-cafe-la-esquina-0001',
          'name': 'Café La Esquina',
          'slug': 'cafe-la-esquina',
          'userCount': 4,
          'activeLicenseCount': 2,
        },
        {
          'id': 'biz-abarrotes-sol-0002',
          'name': 'Abarrotes El Sol',
          'slug': 'abarrotes-el-sol',
          'userCount': 2,
          'activeLicenseCount': 1,
        },
      ],
    );
  }
  if (path == '/admin/businesses/biz-cafe-la-esquina-0001' && method == 'GET') {
    return (
      200,
      {
        'id': 'biz-cafe-la-esquina-0001',
        'name': 'Café La Esquina',
        'slug': 'cafe-la-esquina',
      },
    );
  }
  if (path.endsWith('/devices') && method == 'GET') {
    return (
      200,
      [
        {
          'id': 'dev-caja-1',
          'platform': 'desktop',
          'label': 'Caja 1',
          'createdAt': ago(const Duration(days: 40)),
          'lastSeenAt': ago(const Duration(minutes: 12)),
          'revokedAt': null,
        },
        {
          'id': 'dev-tablet-2',
          'platform': 'mobile',
          'label': 'Tablet piso',
          'createdAt': ago(const Duration(days: 10)),
          'lastSeenAt': null,
          'revokedAt': ago(const Duration(days: 1)),
        },
      ],
    );
  }
  if (path.endsWith('/pairing-codes') &&
      path.contains('/devices/') &&
      method == 'GET') {
    return (
      200,
      [
        {
          'code': '482913',
          'platform': 'desktop',
          'createdAt': ago(const Duration(minutes: 20)),
          'expiresAt': ahead(const Duration(minutes: 10)),
          'usedAt': null,
        },
        {
          'code': '110294',
          'platform': 'mobile',
          'createdAt': ago(const Duration(days: 2)),
          'expiresAt': ago(const Duration(days: 2)),
          'usedAt': ago(const Duration(days: 2)),
        },
      ],
    );
  }
  if (path.endsWith('/pairing-codes') &&
      path.contains('/devices/') &&
      method == 'POST') {
    return (
      200,
      {'code': '739201', 'expiresAt': ahead(const Duration(minutes: 30))},
    );
  }
  if (path.endsWith('/users') && method == 'GET') {
    return (
      200,
      [
        {
          'id': 'usr-1',
          'name': 'Laura Méndez',
          'email': 'laura@cafe.com',
          'phone': '9991112233',
          'role': 'admin',
          'active': true,
        },
        {
          'id': 'usr-2',
          'name': 'Pedro Chan',
          'email': 'pedro@cafe.com',
          'phone': '',
          'role': 'cashier',
          'active': false,
        },
      ],
    );
  }
  if (path == '/admin/comanda/businesses' && method == 'GET') {
    return (
      200,
      [
        {
          'id': 'biz-pizzeria-centro-0001',
          'name': 'Pizzería Centro',
          'activeCaja': {
            'id': 'caja-1',
            'name': 'Caja barra',
            'appVersion': '1.4.2',
            'connected': true,
            'lastSeenAt': ago(const Duration(minutes: 3)),
          },
          'cajasTotal': 2,
        },
        {
          'id': 'biz-pizzeria-norte-0002',
          'name': 'Pizzería Norte',
          'activeCaja': null,
          'cajasTotal': 0,
        },
      ],
    );
  }
  if (path == '/admin/comanda/businesses/biz-pizzeria-centro-0001' &&
      method == 'GET') {
    return (
      200,
      {
        'id': 'biz-pizzeria-centro-0001',
        'name': 'Pizzería Centro',
        'createdAt': ago(const Duration(days: 80)),
        'cajas': [
          {
            'id': 'caja-1',
            'name': 'Caja barra',
            'appVersion': '1.4.2',
            'connected': true,
            'lastSeenAt': ago(const Duration(minutes: 3)),
            'createdAt': ago(const Duration(days: 20)),
            'revokedAt': null,
          },
          {
            'id': 'caja-0',
            'name': 'Caja anterior',
            'createdAt': ago(const Duration(days: 60)),
            'revokedAt': ago(const Duration(days: 20)),
          },
        ],
      },
    );
  }
  if (path ==
          '/admin/comanda/businesses/biz-pizzeria-centro-0001/pairing-codes' &&
      method == 'GET') {
    return (
      200,
      [
        {
          'id': 'code-1',
          'status': 'active',
          'createdAt': ago(const Duration(minutes: 30)),
          'expiresAt': ahead(const Duration(minutes: 15)),
          'cajaId': null,
        },
        {
          'id': 'code-2',
          'status': 'used',
          'createdAt': ago(const Duration(days: 3)),
          'expiresAt': ago(const Duration(days: 3)),
          'cajaId': 'caja-1',
        },
      ],
    );
  }
  if (path.endsWith('/pairing-codes') && method == 'POST') {
    return (
      200,
      {'code': 'K4M2-9PQX', 'expiresAt': ahead(const Duration(minutes: 15))},
    );
  }
  if (path == '/admin/license-requests') {
    return (
      200,
      [
        {
          'id': 'lic-1',
          'status': 'pending',
          'requestedAt': ago(const Duration(hours: 2)),
          'device': {
            'platform': 'desktop',
            'label': 'Caja 1',
            'business': {'name': 'Café La Esquina'},
          },
        },
        {
          'id': 'lic-2',
          'status': 'active',
          'requestedAt': ago(const Duration(days: 4)),
          'device': {
            'platform': 'mobile',
            'label': 'Tablet piso',
            'business': {'name': 'Abarrotes El Sol'},
          },
        },
      ],
    );
  }
  if (path == '/admin/offline-license-requests') {
    return (
      200,
      [
        {
          'id': 'off-1',
          'status': 'pending',
          'hardwareId': 'A1B2C3D4E5F60718293A4B5C6D7E8F90',
          'businessName': 'Café La Esquina',
          'requestedAt': ago(const Duration(hours: 5)),
          'licenseKey': '',
        },
      ],
    );
  }
  if (path == '/admin/license-requests/generate-key' && method == 'POST') {
    return (200, {'licenseKey': 'POS2-AAAA-BBBB-CCCC-DDDD'});
  }
  if (path == '/admin/demo-requests') {
    return (
      200,
      [
        {
          'id': 'demo-1',
          'name': 'Luis Pech',
          'businessName': 'Taquería Don Luis',
          'contact': 'luis@taqueria.com',
          'edition': 'cloud',
          'app': '',
          'createdAt': ago(const Duration(hours: 6)),
          'contacted': false,
        },
      ],
    );
  }
  if (path == '/admin/web-quote-requests') {
    return (
      200,
      [
        {
          'id': 'quote-1',
          'name': 'Ana García',
          'contact': '5512345678',
          'quoteCode': 'WEB-1042',
          'message':
              'Quiero Absolute POS para dos sucursales y una caja extra.',
          'createdAt': ago(const Duration(days: 1)),
          'contacted': false,
          'confirmed': false,
        },
      ],
    );
  }
  if (path == '/admin/metrics') {
    return (
      200,
      {
        'totalClients': 12,
        'totalActiveLicenses': 28,
        'totalUsers': 41,
        'totalCodesGenerated': 63,
        'desktopLicenseCount': 18,
        'mobileLicenseCount': 10,
      },
    );
  }
  if (path == '/platform-admins' && method == 'GET') {
    return (
      200,
      [
        {
          'name': 'Eduardo',
          'username': 'eduardo',
          'email': 'eduardo@absolutesystems.dev',
        },
        {'name': 'Soporte', 'username': 'soporte', 'email': '—'},
      ],
    );
  }
  if (path == '/platform-admins/me') {
    return (
      200,
      {
        'name': 'Eduardo',
        'username': 'eduardo',
        'email': 'eduardo@absolutesystems.dev',
      },
    );
  }
  return (200, {'message': 'ok'});
}

var _planSaved = false;

const _billingAccount = {
  'app': 'absolute-pos',
  'businessId': 'biz-cafe-la-esquina-0001',
  'plan': {
    'id': 'plan-1',
    'businessName': 'Café La Esquina',
    'amount': '450.00',
    'currency': 'MXN',
    'frequency': 'monthly',
    'dueDay': 15,
    'startDate': '2026-09-15',
    'reminderDays': 3,
    'contactName': 'Laura',
    'contactPhone': '999 111 2233',
    'notes': 'Paga por transferencia, pide recibo.',
    'paused': false,
  },
  'status': {
    'status': 'overdue',
    'today': '2026-12-18',
    'nextDueDate': '2026-12-15',
    'upcomingDueDate': '2027-01-15',
    'daysUntilDue': -3,
    'coveredThrough': '2026-11-15',
    'overduePeriods': 1,
    'periodsAhead': 0,
    'amountDue': '450.00',
  },
  'suggestedPayment': {
    'coversFrom': '2026-12-15',
    'periods': 1,
    'amount': '450.00',
  },
  'payments': [
    {
      'id': 'pay-2',
      'amount': '900.00',
      'paidAt': '2026-10-14',
      'coversFrom': '2026-10-15',
      'periods': 2,
      'coversUntil': '2026-12-15',
      'method': 'transfer',
      'reference': 'SPEI 8812',
      'recordedBy': 'eduardo',
      'voidedAt': null,
    },
    {
      'id': 'pay-1',
      'amount': '450.00',
      'paidAt': '2026-09-16',
      'coversFrom': '2026-09-15',
      'periods': 1,
      'coversUntil': '2026-10-15',
      'method': 'cash',
      'recordedBy': 'eduardo',
      'voidedAt': null,
    },
  ],
};
