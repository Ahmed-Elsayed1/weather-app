import 'package:equatable/equatable.dart';

final class CurrentWeather extends Equatable {
  const CurrentWeather({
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

  CurrentWeather copyWith({
    String? cityName,
    String? country,
    bool clearCountry = false,
    double? temperatureCelsius,
    String? description,
    int? conditionCode,
    bool? isDay,
    String? apiIconUrl,
    bool clearApiIconUrl = false,
    double? feelsLikeCelsius,
    bool clearFeelsLikeCelsius = false,
    int? humidityPercent,
    bool clearHumidityPercent = false,
    double? windKph,
    bool clearWindKph = false,
    double? pressureMb,
    bool clearPressureMb = false,
    DateTime? observedAt,
    bool clearObservedAt = false,
    DateTime? fetchedAt,
  }) =>
      CurrentWeather(
        cityName: cityName ?? this.cityName,
        country: clearCountry ? null : country ?? this.country,
        temperatureCelsius: temperatureCelsius ?? this.temperatureCelsius,
        description: description ?? this.description,
        conditionCode: conditionCode ?? this.conditionCode,
        isDay: isDay ?? this.isDay,
        apiIconUrl: clearApiIconUrl ? null : apiIconUrl ?? this.apiIconUrl,
        feelsLikeCelsius: clearFeelsLikeCelsius
            ? null
            : feelsLikeCelsius ?? this.feelsLikeCelsius,
        humidityPercent: clearHumidityPercent
            ? null
            : humidityPercent ?? this.humidityPercent,
        windKph: clearWindKph ? null : windKph ?? this.windKph,
        pressureMb: clearPressureMb ? null : pressureMb ?? this.pressureMb,
        observedAt: clearObservedAt ? null : observedAt ?? this.observedAt,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );

  @override
  List<Object?> get props => [
        cityName,
        country,
        temperatureCelsius,
        description,
        conditionCode,
        isDay,
        apiIconUrl,
        feelsLikeCelsius,
        humidityPercent,
        windKph,
        pressureMb,
        observedAt,
        fetchedAt,
      ];
}
