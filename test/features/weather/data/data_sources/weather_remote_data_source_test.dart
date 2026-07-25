import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:weather_app/core/error/network_exception.dart';
import 'package:weather_app/core/network/network_client.dart';
import 'package:weather_app/features/weather/data/data_sources/weather_remote_data_source.dart';

import '../../support/weather_fixtures.dart';

void main() {
  late _RecordingNetworkClient client;
  late WeatherApiRemoteDataSource dataSource;

  setUp(() {
    client = _RecordingNetworkClient();
    dataSource = WeatherApiRemoteDataSource(
      client: client,
      apiKey: 'test-key',
      baseUrl: 'https://api.weatherapi.com/v1',
    );
  });

  group('WeatherApiRemoteDataSource.getCurrentWeather', () {
    test(
      'given a city, when requested, then current.json receives the key and '
      'trimmed query',
      () async {
        client.response = http.Response(weatherApiBody(), 200);

        await dataSource.getCurrentWeather('  New Cairo  ');

        expect(
          client.lastUri,
          Uri.https(
            'api.weatherapi.com',
            '/v1/current.json',
            const {'key': 'test-key', 'q': 'New Cairo'},
          ),
        );
      },
    );

    test(
      'given a non-ASCII city, when requested, then the query is safely '
      'encoded',
      () async {
        client.response = http.Response(weatherApiBody(), 200);

        await dataSource.getCurrentWeather('  München  ');

        expect(client.lastUri?.queryParameters['q'], 'München');
        expect(client.lastUri.toString(), contains('M%C3%BCnchen'));
      },
    );

    test(
      'given a successful response, when requested, then weather is parsed',
      () async {
        client.response = http.Response(weatherApiBody(), 200);

        final response = await dataSource.getCurrentWeather('Cairo');

        expect(response.cityName, 'Cairo');
        expect(response.conditionCode, 1003);
        expect(
          response.apiIconUrl,
          'https://cdn.weatherapi.com/weather/64x64/day/116.png',
        );
      },
    );

    test(
      'given WeatherAPI code 1006, when requested, then invalid city is '
      'reported',
      () {
        client.response = http.Response(
          '{"error":{"code":1006,"message":"No matching location found."}}',
          400,
        );

        expect(
          dataSource.getCurrentWeather('Invalid'),
          throwsA(
            isA<WeatherRemoteException>().having(
              (error) => error.failure,
              'failure',
              WeatherRemoteFailure.invalidCity,
            ),
          ),
        );
      },
    );

    for (final statusCode in <int>[400, 401, 403, 429, 500]) {
      test(
        'given HTTP $statusCode without code 1006, when requested, then a '
        'service failure is reported',
        () {
          client.response = http.Response(
            '{"error":{"code":9999,"message":"Service failure"}}',
            statusCode,
          );

          expect(
            dataSource.getCurrentWeather('Cairo'),
            throwsA(
              isA<WeatherRemoteException>().having(
                (error) => error.failure,
                'failure',
                WeatherRemoteFailure.service,
              ),
            ),
          );
        },
      );
    }

    test(
      'given malformed JSON with HTTP 200, when requested, then a service '
      'failure is reported',
      () {
        client.response = http.Response('{not-json', 200);

        expect(
          dataSource.getCurrentWeather('Cairo'),
          throwsA(
            isA<WeatherRemoteException>().having(
              (error) => error.failure,
              'failure',
              WeatherRemoteFailure.service,
            ),
          ),
        );
      },
    );

    test(
      'given a non-object JSON payload, when requested, then a service failure '
      'is reported',
      () {
        client.response = http.Response('[]', 200);

        expect(
          dataSource.getCurrentWeather('Cairo'),
          throwsA(isA<WeatherRemoteException>()),
        );
      },
    );

    test(
      'given missing required fields, when requested, then a service failure '
      'is reported',
      () {
        client.response = http.Response(
          '{"location":{"name":"Cairo"},"current":{}}',
          200,
        );

        expect(
          dataSource.getCurrentWeather('Cairo'),
          throwsA(isA<WeatherRemoteException>()),
        );
      },
    );

    test(
      'given a network exception, when requested, then it reaches the '
      'repository unchanged',
      () {
        client.error = const NetworkException();

        expect(
          dataSource.getCurrentWeather('Cairo'),
          throwsA(isA<NetworkException>()),
        );
      },
    );
  });
}

final class _RecordingNetworkClient implements NetworkClient {
  http.Response? response;
  Object? error;
  Uri? lastUri;

  @override
  Future<http.Response> get(Uri uri) async {
    lastUri = uri;
    final requestError = error;
    if (requestError != null) {
      throw requestError;
    }
    return response ?? http.Response('{}', 200);
  }

  @override
  void close() {}
}
