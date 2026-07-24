import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:weather_app/core/error/network_exception.dart';
import 'package:weather_app/core/network/network_client.dart';
import 'package:weather_app/features/weather/data/data_sources/weather_remote_data_source.dart';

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

  test('uses current.json and sends the key and entered city', () async {
    client.response = _successResponse();

    await dataSource.getCurrentWeather('New Cairo');

    final uri = client.lastUri;
    expect(uri, isNotNull);
    expect(uri!.scheme, 'https');
    expect(uri.host, 'api.weatherapi.com');
    expect(uri.path, '/v1/current.json');
    expect(uri.queryParameters, {'key': 'test-key', 'q': 'New Cairo'});
  });

  test('trims and safely encodes a non-ASCII city query', () async {
    client.response = _successResponse();

    await dataSource.getCurrentWeather('  München  ');

    final uri = client.lastUri;
    expect(uri, isNotNull);
    expect(uri!.queryParameters['q'], 'München');
    expect(uri.toString(), contains('M%C3%BCnchen'));
  });

  test('maps the required response and normalizes the icon URL', () async {
    client.response = _successResponse();

    final result = await dataSource.getCurrentWeather('Cairo');

    expect(result.cityName, 'Cairo');
    expect(result.country, 'Egypt');
    expect(result.temperatureCelsius, 26.5);
    expect(result.feelsLikeCelsius, 28);
    expect(result.humidityPercent, 40);
    expect(result.windKph, 18);
    expect(result.pressureMb, 1015);
    expect(result.description, 'Partly cloudy');
    expect(result.conditionCode, 1003);
    expect(result.isDay, isTrue);
    expect(
        result.observedAt,
        DateTime.fromMillisecondsSinceEpoch(
          1721665800 * 1000,
          isUtc: true,
        ));
    expect(
      result.apiIconUrl,
      'https://cdn.weatherapi.com/weather/64x64/day/116.png',
    );
  });

  test('maps WeatherAPI code 1006 to invalid city', () {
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
  });

  for (final statusCode in [401, 429, 500]) {
    test('maps HTTP $statusCode to a service failure', () {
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
    });
  }

  test('maps malformed JSON to a service failure', () {
    client.response = http.Response('{not-json', 200);

    expect(
      dataSource.getCurrentWeather('Cairo'),
      throwsA(isA<WeatherRemoteException>()),
    );
  });

  test('maps missing required fields to a service failure', () {
    client.response = http.Response(
      '{"location":{"name":"Cairo"},"current":{}}',
      200,
    );

    expect(
      dataSource.getCurrentWeather('Cairo'),
      throwsA(isA<WeatherRemoteException>()),
    );
  });

  test('does not hide network exceptions from the repository', () {
    client.error = const NetworkException();

    expect(
      dataSource.getCurrentWeather('Cairo'),
      throwsA(isA<NetworkException>()),
    );
  });
}

http.Response _successResponse() {
  return http.Response('''
    {
      "location": {"name": "Cairo", "country": "Egypt"},
      "current": {
        "temp_c": 26.5,
        "is_day": 1,
        "feelslike_c": 28,
        "humidity": 40,
        "wind_kph": 18,
        "pressure_mb": 1015,
        "last_updated_epoch": 1721665800,
        "condition": {
          "text": "Partly cloudy",
          "icon": "//cdn.weatherapi.com/weather/64x64/day/116.png",
          "code": 1003
        }
      }
    }
    ''', 200);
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
