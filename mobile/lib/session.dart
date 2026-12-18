import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import 'api.dart';
import 'config.dart';
import 'format.dart';

class Session {
  Session({this.onUnauthorized});

  final storage = const FlutterSecureStorage();
  final auth = LocalAuthentication();
  final void Function()? onUnauthorized;

  String? token;
  Json? admin;
  String apiBase = defaultApiBase();
  bool apiBaseSaved = false;

  bool get hasToken => token != null && token!.isNotEmpty;

  Api get api => Api(apiBase, token: token, onUnauthorized: onUnauthorized);

  Future<void> load() async {
    final stored = await storage.read(key: 'apiBase');
    if (stored != null && stored.trim().isNotEmpty) {
      apiBase = stored.trim().replaceAll(RegExp(r'/+$'), '');
      apiBaseSaved = true;
    }
    token = await storage.read(key: 'token');
    final raw = await storage.read(key: 'admin');
    if (raw != null) {
      try {
        admin = asJson(jsonDecode(raw));
      } catch (_) {
        admin = null;
      }
    }
  }

  Future<bool> biometricsAvailable() async {
    try {
      final supported = await auth.canCheckBiometrics;
      if (!supported) return false;
      final enrolled = await auth.getAvailableBiometrics();
      return enrolled.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> unlock() async {
    try {
      return await auth.authenticate(
        localizedReason: 'Desbloquea Absolute Admin',
        biometricOnly: true,
      );
    } catch (_) {
      return false;
    }
  }

  Future<Json> login(String identifier, String password, String base) async {
    final normalized = base.trim().replaceAll(RegExp(r'/+$'), '');
    final data = asJson(
      await Api(normalized).send(
        '/platform-admin/login',
        method: 'POST',
        body: {'identifier': identifier, 'password': password},
      ),
    );
    token = text(data['token']);
    admin = asJson(data['admin']);
    apiBase = normalized;
    apiBaseSaved = true;
    await storage.write(key: 'token', value: token);
    await storage.write(key: 'admin', value: jsonEncode(admin));
    await storage.write(key: 'apiBase', value: apiBase);
    return data;
  }

  Future<void> persistAdmin() async {
    if (admin != null) {
      await storage.write(key: 'admin', value: jsonEncode(admin));
    }
  }

  Future<void> logout() async {
    token = null;
    admin = null;
    await storage.delete(key: 'token');
    await storage.delete(key: 'admin');
  }
}
