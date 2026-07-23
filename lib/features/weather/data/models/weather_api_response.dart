import '../../domain/entities/current_weather.dart';

final class WeatherApiResponse {
  const WeatherApiResponse({
    required this.cityName,
    required this.temperatureCelsius,
    required this.description,
    this.iconUrl,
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
      temperatureCelsius: _requiredNumber(currentValue, 'temp_c'),
      description: _requiredString(conditionValue, 'text'),
      iconUrl: _normalizeIconUrl(conditionValue['icon']),
    );
  }

  final String cityName;
  final double temperatureCelsius;
  final String description;
  final String? iconUrl;

  CurrentWeather toEntity({required DateTime fetchedAt}) {
    return CurrentWeather(
      cityName: cityName,
      temperatureCelsius: temperatureCelsius,
      description: description,
      iconUrl: iconUrl,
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

  static double _requiredNumber(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! num) {
      throw FormatException('Missing or invalid $key.');
    }
    return value.toDouble();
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
