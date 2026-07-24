import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/data/models/models.dart';
import 'package:weather_app/features/weather/domain/entities/entities.dart';

void main() {
  test('round trips condition code, day flag, and API icon URL', () {
    final weather = CurrentWeather(
      cityName: 'Cairo',
      temperatureCelsius: 28,
      description: 'Sunny',
      conditionCode: 1000,
      isDay: true,
      apiIconUrl: 'https://cdn.weatherapi.com/icon.png',
      fetchedAt: DateTime.utc(2026, 7, 24, 9),
    );

    final restored = CachedWeatherModel.fromMap(
      CachedWeatherModel.fromEntity(weather).toMap(),
    ).toEntity();

    expect(restored, weather);
  });

  test('legacy rows without condition metadata remain readable', () {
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
  });
}
