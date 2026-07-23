import 'package:equatable/equatable.dart';

final class CurrentWeather extends Equatable {
  const CurrentWeather({
    required this.cityName,
    required this.temperatureCelsius,
    required this.description,
    required this.fetchedAt,
    this.iconUrl,
  });

  final String cityName;
  final double temperatureCelsius;
  final String description;
  final String? iconUrl;
  final DateTime fetchedAt;

  CurrentWeather copyWith({
    String? cityName,
    double? temperatureCelsius,
    String? description,
    String? iconUrl,
    bool clearIconUrl = false,
    DateTime? fetchedAt,
  }) {
    return CurrentWeather(
      cityName: cityName ?? this.cityName,
      temperatureCelsius: temperatureCelsius ?? this.temperatureCelsius,
      description: description ?? this.description,
      iconUrl: clearIconUrl ? null : iconUrl ?? this.iconUrl,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }

  @override
  List<Object?> get props => [
        cityName,
        temperatureCelsius,
        description,
        iconUrl,
        fetchedAt,
      ];
}
