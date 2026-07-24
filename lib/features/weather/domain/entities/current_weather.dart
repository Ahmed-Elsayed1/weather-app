import 'package:equatable/equatable.dart';

final class CurrentWeather extends Equatable {
  const CurrentWeather({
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

  CurrentWeather copyWith({
    String? cityName,
    String? country,
    bool clearCountry = false,
    double? temperatureCelsius,
    String? description,
    String? iconUrl,
    bool clearIconUrl = false,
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
        iconUrl: clearIconUrl ? null : iconUrl ?? this.iconUrl,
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
        iconUrl,
        feelsLikeCelsius,
        humidityPercent,
        windKph,
        pressureMb,
        observedAt,
        fetchedAt,
      ];
}
