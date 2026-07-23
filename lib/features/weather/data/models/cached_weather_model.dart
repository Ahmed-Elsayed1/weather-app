import '../../domain/entities/current_weather.dart';

final class CachedWeatherModel {
  const CachedWeatherModel({
    required this.cityName,
    required this.temperatureCelsius,
    required this.description,
    required this.fetchedAt,
    this.country,
    this.iconUrl,
    this.feelsLikeCelsius,
    this.humidityPercent,
    this.windKph,
    this.pressureMb,
    this.observedAt,
  });

  factory CachedWeatherModel.fromEntity(CurrentWeather weather) {
    return CachedWeatherModel(
      cityName: weather.cityName,
      country: weather.country,
      temperatureCelsius: weather.temperatureCelsius,
      description: weather.description,
      iconUrl: weather.iconUrl,
      feelsLikeCelsius: weather.feelsLikeCelsius,
      humidityPercent: weather.humidityPercent,
      windKph: weather.windKph,
      pressureMb: weather.pressureMb,
      observedAt: weather.observedAt,
      fetchedAt: weather.fetchedAt,
    );
  }

  factory CachedWeatherModel.fromMap(Map<String, Object?> map) {
    final cityName = map['city_name'];
    final temperature = map['temperature_c'];
    final description = map['description'];
    final fetchedAt = map['fetched_at'];

    if (cityName is! String ||
        temperature is! num ||
        description is! String ||
        fetchedAt is! String) {
      throw const FormatException('Invalid cached weather data.');
    }

    final iconUrl = map['icon_url'];
    return CachedWeatherModel(
      cityName: cityName,
      country: _optionalString(map['country']),
      temperatureCelsius: temperature.toDouble(),
      description: description,
      iconUrl: iconUrl is String ? iconUrl : null,
      feelsLikeCelsius: _optionalDouble(map['feels_like_c']),
      humidityPercent: _optionalInt(map['humidity']),
      windKph: _optionalDouble(map['wind_kph']),
      pressureMb: _optionalDouble(map['pressure_mb']),
      observedAt: _optionalDateTime(map['observed_at']),
      fetchedAt: DateTime.parse(fetchedAt),
    );
  }

  final String cityName;
  final String? country;
  final double temperatureCelsius;
  final String description;
  final String? iconUrl;
  final double? feelsLikeCelsius;
  final int? humidityPercent;
  final double? windKph;
  final double? pressureMb;
  final DateTime? observedAt;
  final DateTime fetchedAt;

  Map<String, Object?> toMap() {
    return {
      'id': 1,
      'city_name': cityName,
      'country': country,
      'temperature_c': temperatureCelsius,
      'description': description,
      'icon_url': iconUrl,
      'feels_like_c': feelsLikeCelsius,
      'humidity': humidityPercent,
      'wind_kph': windKph,
      'pressure_mb': pressureMb,
      'observed_at': observedAt?.toUtc().toIso8601String(),
      'fetched_at': fetchedAt.toUtc().toIso8601String(),
    };
  }

  CurrentWeather toEntity() {
    return CurrentWeather(
      cityName: cityName,
      country: country,
      temperatureCelsius: temperatureCelsius,
      description: description,
      iconUrl: iconUrl,
      feelsLikeCelsius: feelsLikeCelsius,
      humidityPercent: humidityPercent,
      windKph: windKph,
      pressureMb: pressureMb,
      observedAt: observedAt,
      fetchedAt: fetchedAt,
    );
  }

  static String? _optionalString(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }
    return value.trim();
  }

  static double? _optionalDouble(Object? value) {
    return value is num ? value.toDouble() : null;
  }

  static int? _optionalInt(Object? value) {
    return value is num ? value.round() : null;
  }

  static DateTime? _optionalDateTime(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }
}
