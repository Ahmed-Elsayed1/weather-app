import 'package:equatable/equatable.dart';

import '../../../../core/error/error.dart';
import '../../domain/entities/current_weather.dart';

sealed class WeatherState extends Equatable {
  const WeatherState();

  @override
  List<Object?> get props => const [];
}

sealed class WeatherQueryState extends WeatherState {
  const WeatherQueryState({required this.submittedQuery});

  final String submittedQuery;

  @override
  List<Object?> get props => [submittedQuery];
}

final class WeatherInitial extends WeatherState {
  const WeatherInitial();
}

final class WeatherLoading extends WeatherQueryState {
  const WeatherLoading({required super.submittedQuery});
}

final class WeatherSuccess extends WeatherQueryState {
  const WeatherSuccess({
    required this.weather,
    required super.submittedQuery,
  });

  final CurrentWeather weather;

  @override
  List<Object?> get props => [...super.props, weather];
}

final class WeatherInvalidInput extends WeatherState {
  const WeatherInvalidInput();
}

final class WeatherError extends WeatherQueryState {
  const WeatherError({
    required this.failure,
    required super.submittedQuery,
  });

  final WeatherFailure failure;

  @override
  List<Object?> get props => [...super.props, failure];
}

final class WeatherCachedOnStartup extends WeatherState {
  const WeatherCachedOnStartup({required this.weather});

  final CurrentWeather weather;

  @override
  List<Object?> get props => [weather];
}

final class WeatherCachedFallback extends WeatherQueryState {
  const WeatherCachedFallback({
    required this.weather,
    required this.failure,
    required super.submittedQuery,
  }) : assert(failure != WeatherFailure.invalidCity);

  final CurrentWeather weather;
  final WeatherFailure failure;

  @override
  List<Object?> get props => [...super.props, weather, failure];
}
