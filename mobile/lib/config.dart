import 'package:flutter/foundation.dart';

/// URL del API (`backend-absolute-pos`), sin slash final.
/// Se puede cambiar en el login; queda guardada en el teléfono.
/// También se puede fijar al compilar: `--dart-define=API_URL=https://...`
String defaultApiBase() {
  const fromEnv = String.fromEnvironment('API_URL');
  if (fromEnv.isNotEmpty) return fromEnv.replaceAll(RegExp(r'/+$'), '');
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:3000';
  }
  return 'http://localhost:3000';
}
