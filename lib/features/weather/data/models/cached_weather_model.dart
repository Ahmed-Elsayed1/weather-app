import '../../domain/entities/entities.dart';

final class CachedWeatherModel {
  const CachedWeatherModel({
    required this.cityName,
    required this.temperatureCelsius,
    required this.description,
    required this.conditionCode,
    required this.isDay,
    required this.fetchedAt,
    this.country,
    this.apiIconUrl,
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
      conditionCode: weather.conditionCode,
      isDay: weather.isDay,
      apiIconUrl: weather.apiIconUrl,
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

    final apiIconUrl = map['icon_url'];
    final conditionCode = _optionalInt(map['condition_code']) ?? 0;
    final isDayValue = _optionalInt(map['is_day']);
    return CachedWeatherModel(
      cityName: cityName,
      country: _optionalString(map['country']),
      temperatureCelsius: temperature.toDouble(),
      description: description,
      conditionCode: conditionCode,
      isDay: isDayValue == 1,
      apiIconUrl: apiIconUrl is String ? apiIconUrl : null,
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
  final int conditionCode;
  final bool isDay;
  final String? apiIconUrl;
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
      'condition_code': conditionCode,
      'is_day': isDay ? 1 : 0,
      'icon_url': apiIconUrl,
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
      conditionCode: conditionCode,
      isDay: isDay,
      apiIconUrl: apiIconUrl,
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
