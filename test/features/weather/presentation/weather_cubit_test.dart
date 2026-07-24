import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/weather_failure.dart';
import 'package:weather_app/features/weather/domain/entities/current_weather.dart';
import 'package:weather_app/features/weather/domain/entities/weather_result.dart';
import 'package:weather_app/features/weather/domain/use_cases/get_cached_weather.dart';
import 'package:weather_app/features/weather/domain/use_cases/get_current_weather.dart';
import 'package:weather_app/features/weather/presentation/cubit/weather_cubit.dart';

class _MockGetCurrentWeather extends Mock implements GetCurrentWeather {}

class _MockGetCachedWeather extends Mock implements GetCachedWeather {}

void main() {
  final cairoWeather = CurrentWeather(
    cityName: 'Cairo',
    country: 'Egypt',
    temperatureCelsius: 26,
    description: 'Sunny',
    conditionCode: 1000,
    isDay: true,
    feelsLikeCelsius: 28,
    humidityPercent: 40,
    windKph: 18,
    pressureMb: 1015,
    observedAt: DateTime.utc(2026, 7, 22, 15, 41),
    fetchedAt: DateTime.utc(2026, 7, 22, 16, 30),
  );
  final londonWeather = CurrentWeather(
    cityName: 'London',
    temperatureCelsius: 18,
    description: 'Cloudy',
    conditionCode: 1006,
    isDay: false,
    fetchedAt: DateTime.utc(2026, 7, 22, 16, 31),
  );

  late GetCurrentWeather getCurrentWeather;
  late GetCachedWeather getCachedWeather;

  WeatherCubit buildCubit() {
    return WeatherCubit(
      getCurrentWeather: getCurrentWeather,
      getCachedWeather: getCachedWeather,
    );
  }

  setUp(() {
    getCurrentWeather = _MockGetCurrentWeather();
    getCachedWeather = _MockGetCachedWeather();
    when(() => getCachedWeather()).thenAnswer((_) async => null);
  });

  test('starts without making a weather or cache request', () async {
    final cubit = buildCubit();

    expect(cubit.state, const WeatherState());
    verifyNever(() => getCurrentWeather(any()));
    verifyNever(() => getCachedWeather());

    await cubit.close();
  });

  blocTest<WeatherCubit, WeatherState>(
    'loads saved weather without calling the remote use case',
    setUp: () {
      when(() => getCachedWeather()).thenAnswer((_) async => cairoWeather);
    },
    build: buildCubit,
    act: (cubit) => cubit.loadCachedWeather(),
    expect: () => [
      WeatherState(
        status: WeatherStatus.cachedSuccess,
        weather: cairoWeather,
        submittedQuery: 'Cairo',
      ),
    ],
    verify: (_) => verifyNever(() => getCurrentWeather(any())),
  );

  blocTest<WeatherCubit, WeatherState>(
    'rejects whitespace without calling the weather use case',
    build: buildCubit,
    act: (cubit) => cubit.search('   '),
    expect: () => [const WeatherState(status: WeatherStatus.invalidInput)],
    verify: (_) => verifyNever(() => getCurrentWeather(any())),
  );

  blocTest<WeatherCubit, WeatherState>(
    'clears field validation when input changes',
    build: buildCubit,
    seed: () => const WeatherState(status: WeatherStatus.invalidInput),
    act: (cubit) => cubit.clearInputValidation(),
    expect: () => [const WeatherState()],
  );

  blocTest<WeatherCubit, WeatherState>(
    'emits loading then success and trims the city',
    setUp: () {
      when(
        () => getCurrentWeather('Cairo'),
      ).thenAnswer((_) async => WeatherResult.fresh(cairoWeather));
    },
    build: buildCubit,
    act: (cubit) => cubit.search('  Cairo  '),
    expect: () => [
      const WeatherState(
        status: WeatherStatus.loading,
        submittedQuery: 'Cairo',
      ),
      WeatherState(
        status: WeatherStatus.success,
        weather: cairoWeather,
        submittedQuery: 'Cairo',
      ),
    ],
  );

  for (final failure in WeatherFailure.values) {
    blocTest<WeatherCubit, WeatherState>(
      'emits a typed error for ${failure.name}',
      setUp: () {
        when(
          () => getCurrentWeather('Cairo'),
        ).thenAnswer((_) async => WeatherResult.failure(failure));
      },
      build: buildCubit,
      act: (cubit) => cubit.search('Cairo'),
      expect: () => [
        const WeatherState(
          status: WeatherStatus.loading,
          submittedQuery: 'Cairo',
        ),
        WeatherState(
          status: WeatherStatus.error,
          failure: failure,
          submittedQuery: 'Cairo',
        ),
      ],
    );
  }

  blocTest<WeatherCubit, WeatherState>(
    'emits cached success with the original failure',
    setUp: () {
      when(() => getCurrentWeather('London')).thenAnswer(
        (_) async => WeatherResult.cached(cairoWeather, WeatherFailure.network),
      );
    },
    build: buildCubit,
    act: (cubit) => cubit.search('London'),
    expect: () => [
      const WeatherState(
        status: WeatherStatus.loading,
        submittedQuery: 'London',
      ),
      WeatherState(
        status: WeatherStatus.cachedSuccess,
        weather: cairoWeather,
        failure: WeatherFailure.network,
        submittedQuery: 'London',
      ),
    ],
  );

  test('retry repeats the latest valid city query', () async {
    var requestCount = 0;
    when(() => getCurrentWeather('Cairo')).thenAnswer((_) async {
      requestCount++;
      if (requestCount == 1) {
        return const WeatherResult.failure(WeatherFailure.network);
      }
      return WeatherResult.fresh(cairoWeather);
    });
    final cubit = buildCubit();

    await cubit.search('Cairo');
    expect(cubit.state.failure, WeatherFailure.network);

    await cubit.retry();

    verify(() => getCurrentWeather('Cairo')).called(2);
    expect(cubit.state.status, WeatherStatus.success);
    expect(cubit.state.weather, cairoWeather);

    await cubit.close();
  });

  test('suppresses duplicate submissions while loading', () async {
    final response = Completer<WeatherResult>();
    when(() => getCurrentWeather('Cairo')).thenAnswer((_) => response.future);
    final cubit = buildCubit();

    final firstRequest = cubit.search('Cairo');
    await Future<void>.delayed(Duration.zero);
    await cubit.search('Cairo');

    verify(() => getCurrentWeather('Cairo')).called(1);
    response.complete(WeatherResult.fresh(cairoWeather));
    await firstRequest;
    expect(cubit.state.weather, cairoWeather);

    await cubit.close();
  });

  test('startup cache cannot overwrite a newer search result', () async {
    final cacheResponse = Completer<CurrentWeather?>();
    when(() => getCachedWeather()).thenAnswer((_) => cacheResponse.future);
    when(
      () => getCurrentWeather('London'),
    ).thenAnswer((_) async => WeatherResult.fresh(londonWeather));
    final cubit = buildCubit();

    final cacheRequest = cubit.loadCachedWeather();
    await Future<void>.delayed(Duration.zero);
    await cubit.search('London');
    cacheResponse.complete(cairoWeather);
    await cacheRequest;

    expect(cubit.state.weather, londonWeather);
    expect(cubit.state.status, WeatherStatus.success);

    await cubit.close();
  });

  test('a newer city search wins over an older in-flight request', () async {
    final cairoResponse = Completer<WeatherResult>();
    final londonResponse = Completer<WeatherResult>();
    when(
      () => getCurrentWeather('Cairo'),
    ).thenAnswer((_) => cairoResponse.future);
    when(
      () => getCurrentWeather('London'),
    ).thenAnswer((_) => londonResponse.future);
    final cubit = buildCubit();

    final cairoRequest = cubit.search('Cairo');
    await Future<void>.delayed(Duration.zero);
    final londonRequest = cubit.search('London');
    londonResponse.complete(WeatherResult.fresh(londonWeather));
    await londonRequest;
    cairoResponse.complete(WeatherResult.fresh(cairoWeather));
    await cairoRequest;

    expect(cubit.state.status, WeatherStatus.success);
    expect(cubit.state.weather, londonWeather);
    expect(cubit.state.submittedQuery, 'London');

    await cubit.close();
  });
}
