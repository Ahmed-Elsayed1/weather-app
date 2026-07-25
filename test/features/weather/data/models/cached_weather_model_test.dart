import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/data/models/cached_weather_model.dart';

import '../../support/weather_fixtures.dart';

void main() {
  group('CachedWeatherModel', () {
    test(
      'given complete weather, when persisted and restored, then every field '
      'round trips',
      () {
        final weather = weatherFixture();

        final map = CachedWeatherModel.fromEntity(weather).toMap();
        final restored = CachedWeatherModel.fromMap(map).toEntity();

        expect(restored, weather);
        expect(map, {
          'id': 1,
          'city_name': 'Cairo',
          'country': 'Egypt',
          'temperature_c': 26.5,
          'description': 'Partly cloudy',
          'condition_code': 1003,
          'is_day': 1,
          'icon_url': 'https://cdn.weatherapi.com/weather/64x64/day/116.png',
          'feels_like_c': 28,
          'humidity': 40,
          'wind_kph': 18,
          'pressure_mb': 1015,
          'observed_at': testObservedAt.toIso8601String(),
          'fetched_at': testFetchedAt.toIso8601String(),
        });
      },
    );

    test(
      'given missing optional values, when restored, then they remain null',
      () {
        final weather = weatherFixture().copyWith(
          clearCountry: true,
          clearApiIconUrl: true,
          clearFeelsLikeCelsius: true,
          clearHumidityPercent: true,
          clearWindKph: true,
          clearPressureMb: true,
          clearObservedAt: true,
        );

        final restored = CachedWeatherModel.fromMap(
          CachedWeatherModel.fromEntity(weather).toMap(),
        ).toEntity();

        expect(restored, weather);
      },
    );

    test(
      'given a legacy row, when restored, then condition metadata uses safe '
      'fallbacks',
      () {
        final restored = CachedWeatherModel.fromMap({
          'id': 1,
          'city_name': 'Cairo',
          'temperature_c': 28,
          'description': 'Sunny',
          'icon_url': 'https://cdn.weatherapi.com/legacy.png',
          'fetched_at': '2026-07-24T09:00:00.000Z',
        }).toEntity();

        expect(restored.conditionCode, 0);
        expect(restored.isDay, isFalse);
        expect(
          restored.apiIconUrl,
          'https://cdn.weatherapi.com/legacy.png',
        );
      },
    );

    test(
      'given an offset timestamp, when persisted, then it is normalized to UTC',
      () {
        final weather = weatherFixture(
          fetchedAt: DateTime.parse('2026-07-22T18:30:00+02:00'),
          observedAt: DateTime.parse('2026-07-22T17:10:00+02:00'),
        );

        final map = CachedWeatherModel.fromEntity(weather).toMap();

        expect(map['fetched_at'], '2026-07-22T16:30:00.000Z');
        expect(map['observed_at'], '2026-07-22T15:10:00.000Z');
      },
    );

    for (final invalidRow in <Map<String, Object?>>[
      {
        'temperature_c': 28,
        'description': 'Sunny',
        'fetched_at': '2026-07-24T09:00:00.000Z',
      },
      {
        'city_name': 'Cairo',
        'description': 'Sunny',
        'fetched_at': '2026-07-24T09:00:00.000Z',
      },
      {
        'city_name': 'Cairo',
        'temperature_c': 28,
        'fetched_at': '2026-07-24T09:00:00.000Z',
      },
      {
        'city_name': 'Cairo',
        'temperature_c': 28,
        'description': 'Sunny',
      },
    ]) {
      test(
        'given a row missing a required value, when parsed, then it fails',
        () {
          expect(
            () => CachedWeatherModel.fromMap(invalidRow),
            throwsA(isA<FormatException>()),
          );
        },
      );
    }
  });
}
