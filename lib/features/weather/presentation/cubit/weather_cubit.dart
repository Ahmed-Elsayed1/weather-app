import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/weather_failure.dart';
import '../../domain/entities/current_weather.dart';
import '../../domain/entities/weather_result.dart';
import '../../domain/use_cases/get_cached_weather.dart';
import '../../domain/use_cases/get_current_weather.dart';

enum WeatherStatus {
  initial,
  loading,
  success,
  invalidInput,
  error,
  cachedSuccess,
}

final class WeatherState extends Equatable {
  const WeatherState({
    this.status = WeatherStatus.initial,
    this.weather,
    this.failure,
    this.submittedQuery,
  });

  final WeatherStatus status;
  final CurrentWeather? weather;
  final WeatherFailure? failure;
  final String? submittedQuery;

  @override
  List<Object?> get props => [status, weather, failure, submittedQuery];
}

class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit({
    required GetCurrentWeather getCurrentWeather,
    required GetCachedWeather getCachedWeather,
  })  : _getCurrentWeather = getCurrentWeather,
        _getCachedWeather = getCachedWeather,
        super(const WeatherState());

  final GetCurrentWeather _getCurrentWeather;
  final GetCachedWeather _getCachedWeather;

  // Guards against slower startup-cache or search responses overwriting
  // the newest user-requested state.
  int _operationId = 0;
  String? _lastValidCity;

  Future<void> loadCachedWeather() async {
    final operationId = ++_operationId;
    final cachedWeather = await _getCachedWeather();
    if (!_canEmit(operationId) || cachedWeather == null) {
      return;
    }
    emit(
      WeatherState(
        status: WeatherStatus.cachedSuccess,
        weather: cachedWeather,
        submittedQuery: cachedWeather.cityName,
      ),
    );
  }

  Future<void> search(String input) async {
    final city = input.trim();
    if (city.isEmpty) {
      _operationId++;
      emit(const WeatherState(status: WeatherStatus.invalidInput));
      return;
    }

    if (state.status == WeatherStatus.loading && state.submittedQuery == city) {
      return;
    }

    _lastValidCity = city;
    final operationId = ++_operationId;
    emit(WeatherState(status: WeatherStatus.loading, submittedQuery: city));

    try {
      final result = await _getCurrentWeather(city);
      if (!_canEmit(operationId)) {
        return;
      }

      switch (result.type) {
        case WeatherResultType.fresh:
          emit(
            WeatherState(
              status: WeatherStatus.success,
              weather: result.weather,
              submittedQuery: city,
            ),
          );
        case WeatherResultType.cached:
          emit(
            WeatherState(
              status: WeatherStatus.cachedSuccess,
              weather: result.weather,
              failure: result.failure,
              submittedQuery: city,
            ),
          );
        case WeatherResultType.failure:
          emit(
            WeatherState(
              status: WeatherStatus.error,
              failure: result.failure ?? WeatherFailure.service,
              submittedQuery: city,
            ),
          );
      }
    } catch (_) {
      if (_canEmit(operationId)) {
        emit(
          WeatherState(
            status: WeatherStatus.error,
            failure: WeatherFailure.service,
            submittedQuery: city,
          ),
        );
      }
    }
  }

  void clearInputValidation() {
    if (state.status == WeatherStatus.invalidInput) {
      emit(const WeatherState());
    }
  }

  Future<void> retry() async {
    final city = _lastValidCity;
    if (city == null) {
      return search('');
    }
    return search(city);
  }

  bool _canEmit(int operationId) {
    return !isClosed && operationId == _operationId;
  }
}
