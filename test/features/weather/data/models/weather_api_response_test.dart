import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/data/models/weather_api_response.dart';

import '../../support/weather_fixtures.dart';

void main() {
  group('WeatherApiResponse.fromJson', () {
    test(
      'given a complete payload, when parsed, then required and optional '
      'weather values are mapped',
      () {
        final response = WeatherApiResponse.fromJson(weatherApiJsonFixture());

        expect(response.cityName, 'Cairo');
        expect(response.country, 'Egypt');
        expect(response.temperatureCelsius, 26.5);
        expect(response.description, 'Partly cloudy');
        expect(response.conditionCode, 1003);
        expect(response.isDay, isTrue);
        expect(
          response.apiIconUrl,
          'https://cdn.weatherapi.com/weather/64x64/day/116.png',
        );
        expect(response.feelsLikeCelsius, 28);
        expect(response.humidityPercent, 40);
        expect(response.windKph, 18);
        expect(response.pressureMb, 1015);
        expect(response.observedAt, testObservedAt);
      },
    );

    test(
      'given only required fields, when parsed, then optional values are null',
      () {
        final json = weatherApiJsonFixture();
        final location = json['location'] as Map<String, dynamic>;
        final current = json['current'] as Map<String, dynamic>;
        final condition = current['condition'] as Map<String, dynamic>;
        location.remove('country');
        current
          ..remove('feelslike_c')
          ..remove('humidity')
          ..remove('wind_kph')
          ..remove('pressure_mb')
          ..remove('last_updated_epoch');
        condition.remove('icon');

        final response = WeatherApiResponse.fromJson(json);

        expect(response.country, isNull);
        expect(response.apiIconUrl, isNull);
        expect(response.feelsLikeCelsius, isNull);
        expect(response.humidityPercent, isNull);
        expect(response.windKph, isNull);
        expect(response.pressureMb, isNull);
        expect(response.observedAt, isNull);
      },
    );

    test(
      'given optional fields with unsupported types, when parsed, then they '
      'are ignored',
      () {
        final json = weatherApiJsonFixture();
        final location = json['location'] as Map<String, dynamic>;
        final current = json['current'] as Map<String, dynamic>;
        final condition = current['condition'] as Map<String, dynamic>;
        location['country'] = 42;
        current
          ..['feelslike_c'] = 'warm'
          ..['humidity'] = '40'
          ..['wind_kph'] = '18'
          ..['pressure_mb'] = '1015'
          ..['last_updated_epoch'] = 'invalid';
        condition['icon'] = 113;

        final response = WeatherApiResponse.fromJson(json);

        expect(response.country, isNull);
        expect(response.apiIconUrl, isNull);
        expect(response.feelsLikeCelsius, isNull);
        expect(response.humidityPercent, isNull);
        expect(response.windKph, isNull);
        expect(response.pressureMb, isNull);
        expect(response.observedAt, isNull);
      },
    );

    test('given a missing location section, when parsed, then it fails', () {
      final json = weatherApiJsonFixture()..remove('location');

      expect(
        () => WeatherApiResponse.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('given a missing current section, when parsed, then it fails', () {
      final json = weatherApiJsonFixture()..remove('current');

      expect(
        () => WeatherApiResponse.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('given a missing condition section, when parsed, then it fails', () {
      final json = weatherApiJsonFixture();
      final current = json['current'] as Map<String, dynamic>;
      current.remove('condition');

      expect(
        () => WeatherApiResponse.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('given a blank city name, when parsed, then it fails', () {
      final json = weatherApiJsonFixture();
      final location = json['location'] as Map<String, dynamic>;
      location['name'] = '   ';

      expect(
        () => WeatherApiResponse.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('given a nonnumeric temperature, when parsed, then it fails', () {
      final json = weatherApiJsonFixture();
      final current = json['current'] as Map<String, dynamic>;
      current['temp_c'] = '26';

      expect(
        () => WeatherApiResponse.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('given a fractional condition code, when parsed, then it fails', () {
      final json = weatherApiJsonFixture();
      final current = json['current'] as Map<String, dynamic>;
      final condition = current['condition'] as Map<String, dynamic>;
      condition['code'] = 1003.5;

      expect(
        () => WeatherApiResponse.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('given an invalid day flag, when parsed, then it fails', () {
      final json = weatherApiJsonFixture();
      final current = json['current'] as Map<String, dynamic>;
      current['is_day'] = 2;

      expect(
        () => WeatherApiResponse.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });
  });

  test(
    'given a parsed response, when converted to the domain, then the supplied '
    'fetch timestamp is retained',
    () {
      final response = WeatherApiResponse.fromJson(weatherApiJsonFixture());

      final weather = response.toEntity(fetchedAt: testFetchedAt);

      expect(weather, weatherFixture());
    },
  );
}
