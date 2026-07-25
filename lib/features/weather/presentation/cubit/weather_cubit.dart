import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error.dart';
import '../../domain/domain.dart';
import 'weather_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit({
    required GetCurrentWeather getCurrentWeather,
    required GetCachedWeather getCachedWeather,
  })  : _getCurrentWeather = getCurrentWeather,
        _getCachedWeather = getCachedWeather,
        super(const WeatherInitial());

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
      WeatherCachedOnStartup(weather: cachedWeather),
    );
  }

  Future<void> search(String input) async {
    final city = input.trim();
    if (city.isEmpty) {
      _operationId++;
      emit(const WeatherInvalidInput());
      return;
    }

    final currentState = state;
    if (currentState is WeatherLoading && currentState.submittedQuery == city) {
      return;
    }

    _lastValidCity = city;
    final operationId = ++_operationId;
    emit(WeatherLoading(submittedQuery: city));

    try {
      final result = await _getCurrentWeather(city);
      if (!_canEmit(operationId)) {
        return;
      }

      switch (result.type) {
        case WeatherResultType.fresh:
          final weather = result.weather;
          if (weather == null) {
            emit(
              WeatherError(
                failure: WeatherFailure.service,
                submittedQuery: city,
              ),
            );
            return;
          }
          emit(WeatherSuccess(weather: weather, submittedQuery: city));
        case WeatherResultType.cached:
          final weather = result.weather;
          final failure = result.failure ?? WeatherFailure.service;
          if (weather == null || failure == WeatherFailure.invalidCity) {
            emit(WeatherError(failure: failure, submittedQuery: city));
            return;
          }
          emit(
            WeatherCachedFallback(
              weather: weather,
              failure: failure,
              submittedQuery: city,
            ),
          );
        case WeatherResultType.failure:
          emit(
            WeatherError(
              failure: result.failure ?? WeatherFailure.service,
              submittedQuery: city,
            ),
          );
      }
    } catch (_) {
      if (_canEmit(operationId)) {
        emit(
          WeatherError(
            failure: WeatherFailure.service,
            submittedQuery: city,
          ),
        );
      }
    }
  }

  void clearInputValidation() {
    if (state is WeatherInvalidInput) {
      emit(const WeatherInitial());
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
