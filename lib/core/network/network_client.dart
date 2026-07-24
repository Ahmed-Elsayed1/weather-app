import 'dart:async';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;

import '../error/error.dart';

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
    // The URI contains the API key, so diagnostics intentionally describe the
    // failure without logging the request URL.
    try {
      return await _client.get(uri).timeout(_requestTimeout);
    } on TimeoutException catch (error, stackTrace) {
      developer.log(
        'Weather request timed out.',
        name: 'weather.network',
        error: error,
        stackTrace: stackTrace,
      );
      throw const NetworkException();
    } on http.ClientException catch (error, stackTrace) {
      developer.log(
        'Weather request failed before receiving a response.',
        name: 'weather.network',
        error: error,
        stackTrace: stackTrace,
      );
      throw const NetworkException();
    }
  }

  @override
  void close() {
    _client.close();
  }
}
