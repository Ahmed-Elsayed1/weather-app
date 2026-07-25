import 'dart:convert';

import 'package:weather_app/features/weather/data/models/weather_api_response.dart';
import 'package:weather_app/features/weather/domain/entities/current_weather.dart';

final testFetchedAt = DateTime.utc(2026, 7, 22, 16, 30);
final testObservedAt = DateTime.utc(2024, 7, 22, 15, 10);

CurrentWeather weatherFixture({
  String cityName = 'Cairo',
  String? country = 'Egypt',
  double temperatureCelsius = 26.5,
  String description = 'Partly cloudy',
  int conditionCode = 1003,
  bool isDay = true,
  String? apiIconUrl = 'https://cdn.weatherapi.com/weather/64x64/day/116.png',
  double? feelsLikeCelsius = 28,
  int? humidityPercent = 40,
  double? windKph = 18,
  double? pressureMb = 1015,
  DateTime? observedAt,
  DateTime? fetchedAt,
}) {
  return CurrentWeather(
    cityName: cityName,
    country: country,
    temperatureCelsius: temperatureCelsius,
    description: description,
    conditionCode: conditionCode,
    isDay: isDay,
    apiIconUrl: apiIconUrl,
    feelsLikeCelsius: feelsLikeCelsius,
    humidityPercent: humidityPercent,
    windKph: windKph,
    pressureMb: pressureMb,
    observedAt: observedAt ?? testObservedAt,
    fetchedAt: fetchedAt ?? testFetchedAt,
  );
}

WeatherApiResponse weatherApiResponseFixture({
  String cityName = 'Cairo',
  String? country = 'Egypt',
}) {
  return WeatherApiResponse(
    cityName: cityName,
    country: country,
    temperatureCelsius: 26.5,
    description: 'Partly cloudy',
    conditionCode: 1003,
    isDay: true,
    apiIconUrl: 'https://cdn.weatherapi.com/weather/64x64/day/116.png',
    feelsLikeCelsius: 28,
    humidityPercent: 40,
    windKph: 18,
    pressureMb: 1015,
    observedAt: testObservedAt,
  );
}

Map<String, dynamic> weatherApiJsonFixture() {
  return <String, dynamic>{
    'location': <String, dynamic>{
      'name': ' Cairo ',
      'country': ' Egypt ',
    },
    'current': <String, dynamic>{
      'temp_c': 26.5,
      'is_day': 1,
      'feelslike_c': 28,
      'humidity': 40,
      'wind_kph': 18,
      'pressure_mb': 1015,
      'last_updated_epoch': testObservedAt.millisecondsSinceEpoch ~/ 1000,
      'condition': <String, dynamic>{
        'text': ' Partly cloudy ',
        'icon': ' //cdn.weatherapi.com/weather/64x64/day/116.png ',
        'code': 1003,
      },
    },
  };
}

String weatherApiBody([Map<String, dynamic>? json]) {
  return jsonEncode(json ?? weatherApiJsonFixture());
}
