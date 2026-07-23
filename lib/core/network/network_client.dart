import 'dart:async';

import 'package:http/http.dart' as http;

import '../error/network_exception.dart';

abstract interface class NetworkClient {
  Future<http.Response> get(Uri uri);

  void close();
}

final class HttpNetworkClient implements NetworkClient {
  HttpNetworkClient({
    required http.Client client,
    required Duration requestTimeout,
  })  : _client = client,
        _requestTimeout = requestTimeout;

  final http.Client _client;
  final Duration _requestTimeout;

  @override
  Future<http.Response> get(Uri uri) async {
    try {
      return await _client.get(uri).timeout(_requestTimeout);
    } on TimeoutException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }
  }

  @override
  void close() {
    _client.close();
  }
}
