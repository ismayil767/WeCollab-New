import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Where the WeCollab API lives during local development.
///
/// The Android emulator reaches the host machine on 10.0.2.2, everything else
/// on localhost. Override with:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:5274
///
/// `defaultTargetPlatform` is used rather than `dart:io`, which cannot be
/// imported in a web build.
String defaultApiBaseUrl() {
  const fromEnv = String.fromEnvironment('API_BASE_URL');
  if (fromEnv.isNotEmpty) return fromEnv;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:5274';
  }
  return 'http://localhost:5274';
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);
  final int statusCode;
  final String message;
  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ?? defaultApiBaseUrl(),
        _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  String? _token;

  String? get token => _token;
  set token(String? value) => _token = value;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final params = <String, String>{};
    if (query != null) {
      query.forEach((key, value) {
        if (value == null) return;
        final text = '$value';
        if (text.isNotEmpty) params[key] = text;
      });
    }
    return Uri.parse('$baseUrl$path')
        .replace(queryParameters: params.isEmpty ? null : params);
  }

  Future<dynamic> get(String path, [Map<String, dynamic>? query]) =>
      _send(() => _client.get(_uri(path, query), headers: _headers));

  Future<dynamic> post(String path, [Object? body]) => _send(() => _client.post(
        _uri(path),
        headers: _headers,
        body: body == null ? null : jsonEncode(body),
      ));

  Future<dynamic> put(String path, [Object? body]) => _send(() => _client.put(
        _uri(path),
        headers: _headers,
        body: body == null ? null : jsonEncode(body),
      ));

  Future<dynamic> delete(String path) =>
      _send(() => _client.delete(_uri(path), headers: _headers));

  /// Runs a request and turns "the server isn't there" into a message a person
  /// can act on, rather than a raw socket error.
  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response res;
    try {
      res = await request().timeout(const Duration(seconds: 70));
    } on Exception {
      throw ApiException(
        0,
        "Can't reach the WeCollab server at $baseUrl. Is the API running?",
      );
    }
    return _decode(res);
  }

  dynamic _decode(http.Response res) {
    Object? body;
    try {
      body = res.body.isEmpty ? null : jsonDecode(res.body);
    } on FormatException {
      body = null; // an HTML error page, say; the status code still tells the story
    }
    if (res.statusCode >= 400) {
      final message = body is Map && body['message'] is String
          ? body['message'] as String
          : 'Request failed';
      throw ApiException(res.statusCode, message);
    }
    return body;
  }

  void close() => _client.close();
}
