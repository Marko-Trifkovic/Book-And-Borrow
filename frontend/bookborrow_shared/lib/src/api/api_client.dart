import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';

class ApiClient {
  static const Duration _timeout = Duration(seconds: 35);

  final String baseUrl;
  final http.Client _http = http.Client();

  String? token;
  VoidCallback? onUnauthorized;

  ApiClient(this.baseUrl);

  Map<String, String> get authHeaders => {if (token != null) 'Authorization': 'Bearer $token'};

  Uri uri(String path, [Map<String, Object?> query = const {}]) {
    final Map<String, Object> parameters = {
      for (final MapEntry<String, Object?> entry in query.entries)
        if (entry.value is Iterable<Object>)
          entry.key: (entry.value as Iterable<Object>).map((Object value) => value.toString()).toList()
        else if (entry.value != null)
          entry.key: entry.value.toString(),
    };

    return Uri.parse('$baseUrl/api/$path').replace(queryParameters: parameters.isEmpty ? null : parameters);
  }

  Future<dynamic> get(String path, {Map<String, Object?> query = const {}}) => _send('GET', uri(path, query));

  Future<Uint8List> getBytes(String path, {Map<String, Object?> query = const {}}) async =>
      (await _request('GET', uri(path, query))).bodyBytes;

  Future<dynamic> post(String path, [Object? body]) => _send('POST', uri(path), body);

  Future<dynamic> put(String path, [Object? body]) => _send('PUT', uri(path), body);

  Future<dynamic> delete(String path) => _send('DELETE', uri(path));

  Future<dynamic> _send(String method, Uri uri, [Object? body]) async => _decode(await _request(method, uri, body));

  Future<http.Response> _request(String method, Uri uri, [Object? body]) async {
    final String? sentToken = token;
    final http.Request request = http.Request(method, uri)..headers.addAll(authHeaders);
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _http.send(request).then(http.Response.fromStream).timeout(_timeout);
    } on TimeoutException {
      throw ApiException('Server ne odgovara. Pokušajte ponovo.');
    } on http.ClientException {
      throw ApiException('Server nije dostupan. Provjerite konekciju.');
    }

    if (response.statusCode == 401) {
      // Zakašnjeli odgovor za stari token ne smije odjaviti novu prijavu.
      if (sentToken != null && sentToken == token) {
        onUnauthorized?.call();
      }
      throw ApiException('Sesija je istekla. Prijavite se ponovo.');
    }

    if (response.statusCode >= 400) {
      throw ApiException.fromResponse(response.statusCode, _decode(response));
    }

    return response;
  }

  Object? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) {
      return null;
    }

    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiException('Server je vratio neočekivan odgovor.');
    }
  }
}
