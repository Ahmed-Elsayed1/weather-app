import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_app/core/error/network_exception.dart';
import 'package:weather_app/core/network/network_client.dart';

void main() {
  final uri = Uri.https(
    'example.com',
    '/weather',
    const {'key': 'test-only-key'},
  );

  test('returns successful HTTP responses', () async {
    final client = HttpNetworkClient(
      client: MockClient((request) async => http.Response('ok', 200)),
      requestTimeout: const Duration(seconds: 1),
    );
    addTearDown(client.close);

    final response = await client.get(uri);

    expect(response.statusCode, 200);
    expect(response.body, 'ok');
  });

  test('maps client exceptions to NetworkException', () async {
    final client = HttpNetworkClient(
      client: MockClient((request) async {
        throw http.ClientException('offline', request.url);
      }),
      requestTimeout: const Duration(seconds: 1),
    );
    addTearDown(client.close);

    expect(client.get(uri), throwsA(isA<NetworkException>()));
  });

  test('maps request timeouts to NetworkException', () async {
    final response = Completer<http.Response>();
    final client = HttpNetworkClient(
      client: MockClient((request) => response.future),
      requestTimeout: const Duration(milliseconds: 1),
    );
    addTearDown(client.close);

    expect(client.get(uri), throwsA(isA<NetworkException>()));
  });
}
