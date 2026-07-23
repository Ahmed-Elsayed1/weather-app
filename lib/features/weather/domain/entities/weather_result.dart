import 'package:equatable/equatable.dart';

import '../../../../core/error/weather_failure.dart';
import 'current_weather.dart';

enum WeatherResultType { fresh, cached, failure }

final class WeatherResult extends Equatable {
  const WeatherResult.fresh(CurrentWeather value)
      : type = WeatherResultType.fresh,
        weather = value,
        failure = null;

  const WeatherResult.cached(CurrentWeather value, WeatherFailure cause)
      : type = WeatherResultType.cached,
        weather = value,
        failure = cause;

  const WeatherResult.failure(WeatherFailure cause)
      : type = WeatherResultType.failure,
        weather = null,
        failure = cause;

  final WeatherResultType type;
  final CurrentWeather? weather;
  final WeatherFailure? failure;

  @override
  List<Object?> get props => [type, weather, failure];
}
