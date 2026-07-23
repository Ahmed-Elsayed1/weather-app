import '../../domain/entities/current_weather.dart';

final class CachedWeatherModel {
  const CachedWeatherModel({
    required this.cityName,
    required this.temperatureCelsius,
    required this.description,
    required this.fetchedAt,
    this.iconUrl,
  });

  factory CachedWeatherModel.fromEntity(CurrentWeather weather) {
    return CachedWeatherModel(
      cityName: weather.cityName,
      temperatureCelsius: weather.temperatureCelsius,
      description: weather.description,
      iconUrl: weather.iconUrl,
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
      temperatureCelsius: temperature.toDouble(),
      description: description,
      iconUrl: iconUrl is String ? iconUrl : null,
      fetchedAt: DateTime.parse(fetchedAt),
    );
  }

  final String cityName;
  final double temperatureCelsius;
  final String description;
  final String? iconUrl;
  final DateTime fetchedAt;

  Map<String, Object?> toMap() {
    return {
      'id': 1,
      'city_name': cityName,
      'temperature_c': temperatureCelsius,
      'description': description,
      'icon_url': iconUrl,
      'fetched_at': fetchedAt.toUtc().toIso8601String(),
    };
  }

  CurrentWeather toEntity() {
    return CurrentWeather(
      cityName: cityName,
      temperatureCelsius: temperatureCelsius,
      description: description,
      iconUrl: iconUrl,
      fetchedAt: fetchedAt,
    );
  }
}
