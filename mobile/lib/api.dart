import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'format.dart';

class ApiException implements Exception {
  ApiException(this.message, this.status);
  final String message;
  final int status;

  @override
  String toString() => message;
}

class Api {
  Api(this.baseUrl, {this.token, this.onUnauthorized});

  final String baseUrl;
  final String? token;
  final void Function()? onUnauthorized;

  Future<dynamic> get(String path) => send(path);

  Future<dynamic> send(
    String path, {
    String method = 'GET',
    Object? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null && token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    final encoded = body == null ? null : jsonEncode(body);
    late http.Response response;
    try {
      final future = switch (method) {
        'POST' => http.post(uri, headers: headers, body: encoded),
        'PATCH' => http.patch(uri, headers: headers, body: encoded),
        'PUT' => http.put(uri, headers: headers, body: encoded),
        'DELETE' => http.delete(uri, headers: headers, body: encoded),
        _ => http.get(uri, headers: headers),
      };
      response = await future.timeout(const Duration(seconds: 25));
    } on TimeoutException {
      throw ApiException('No se pudo conectar con el servidor', 0);
    } catch (err) {
      if (err is ApiException) rethrow;
      throw ApiException('No se pudo conectar con el servidor', 0);
    }
    final data = _decode(response.body);
    if (response.statusCode == 401) onUnauthorized?.call();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _message(data, response.statusCode),
        response.statusCode,
      );
    }
    return data;
  }
}

dynamic _decode(String body) {
  if (body.isEmpty) return null;
  try {
    return jsonDecode(body);
  } catch (_) {
    return null;
  }
}

String _message(dynamic data, int status) {
  if (data is Map) {
    final message = data['message'];
    if (message is List) return message.join(', ');
    if (message is String && message.isNotEmpty) return message;
    final error = data['error'];
    if (error is String && error.isNotEmpty) return error;
  }
  return 'Error $status';
}

Json asObject(dynamic data) => asJson(data);
