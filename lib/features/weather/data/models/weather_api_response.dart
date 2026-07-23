import '../../domain/entities/current_weather.dart';

final class WeatherApiResponse {
  const WeatherApiResponse({
    required this.cityName,
    required this.temperatureCelsius,
    required this.description,
    this.country,
    this.iconUrl,
    this.feelsLikeCelsius,
    this.humidityPercent,
    this.windKph,
    this.pressureMb,
    this.observedAt,
  });

  factory WeatherApiResponse.fromJson(Map<String, dynamic> json) {
    final locationValue = json['location'];
    final currentValue = json['current'];

    if (locationValue is! Map<String, dynamic> ||
        currentValue is! Map<String, dynamic>) {
      throw const FormatException('Missing weather response sections.');
    }

    final conditionValue = currentValue['condition'];
    if (conditionValue is! Map<String, dynamic>) {
      throw const FormatException('Missing weather condition.');
    }

    return WeatherApiResponse(
      cityName: _requiredString(locationValue, 'name'),
      country: _optionalString(locationValue, 'country'),
      temperatureCelsius: _requiredNumber(currentValue, 'temp_c'),
      feelsLikeCelsius: _optionalNumber(currentValue, 'feelslike_c'),
      humidityPercent: _optionalInteger(currentValue, 'humidity'),
      windKph: _optionalNumber(currentValue, 'wind_kph'),
      pressureMb: _optionalNumber(currentValue, 'pressure_mb'),
      description: _requiredString(conditionValue, 'text'),
      iconUrl: _normalizeIconUrl(conditionValue['icon']),
      observedAt: _optionalEpochSeconds(currentValue, 'last_updated_epoch'),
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

  CurrentWeather toEntity({required DateTime fetchedAt}) {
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

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Missing or invalid $key.');
    }
    return value.trim();
  }

  static String? _optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String) {
      return null;
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static double _requiredNumber(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! num) {
      throw FormatException('Missing or invalid $key.');
    }
    return value.toDouble();
  }

  static double? _optionalNumber(Map<String, dynamic> json, String key) {
    final value = json[key];
    return value is num ? value.toDouble() : null;
  }

  static int? _optionalInteger(Map<String, dynamic> json, String key) {
    final value = json[key];
    return value is num ? value.round() : null;
  }

  static DateTime? _optionalEpochSeconds(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];
    if (value is! num) {
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(
      value.toInt() * 1000,
      isUtc: true,
    );
  }

  static String? _normalizeIconUrl(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }

    // WeatherAPI returns protocol-relative icon URLs.
    var normalized = value.trim();
    if (normalized.startsWith('//')) {
      normalized = 'https:$normalized';
    }

    final uri = Uri.tryParse(normalized);
    if (uri == null || uri.host.isEmpty) {
      return null;
    }
    if (uri.scheme == 'http') {
      return uri.replace(scheme: 'https').toString();
    }
    if (uri.scheme != 'https') {
      return null;
    }
    return uri.toString();
  }
}
