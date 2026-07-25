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
import 'package:weather_app/features/weather/presentation/cubit/weather_state.dart';

import '../../support/weather_fixtures.dart';

class _MockGetCurrentWeather extends Mock implements GetCurrentWeather {}

class _MockGetCachedWeather extends Mock implements GetCachedWeather {}

void main() {
  late GetCurrentWeather getCurrentWeather;
  late GetCachedWeather getCachedWeather;
  late CurrentWeather cairoWeather;
  late CurrentWeather londonWeather;

  WeatherCubit buildCubit() {
    return WeatherCubit(
      getCurrentWeather: getCurrentWeather,
      getCachedWeather: getCachedWeather,
    );
  }

  setUp(() {
    cairoWeather = weatherFixture();
    londonWeather = weatherFixture(
      cityName: 'London',
      country: 'United Kingdom',
      temperatureCelsius: 18,
      description: 'Cloudy',
      conditionCode: 1006,
      isDay: false,
    );
    getCurrentWeather = _MockGetCurrentWeather();
    getCachedWeather = _MockGetCachedWeather();
    when(() => getCachedWeather()).thenAnswer((_) async => null);
  });

  test(
    'given a new Cubit, when constructed, then it is initial without making '
    'requests',
    () async {
      final cubit = buildCubit();

      expect(cubit.state, const WeatherInitial());
      verifyNever(() => getCurrentWeather(any()));
      verifyNever(() => getCachedWeather());

      await cubit.close();
    },
  );

  group('loadCachedWeather', () {
    blocTest<WeatherCubit, WeatherState>(
      'given no cache, when loaded, then the initial state is retained',
      build: buildCubit,
      act: (cubit) => cubit.loadCachedWeather(),
      expect: () => <WeatherState>[],
      verify: (_) => verify(() => getCachedWeather()).called(1),
    );

    blocTest<WeatherCubit, WeatherState>(
      'given cached weather, when loaded, then cached success is emitted '
      'without a remote request',
      setUp: () {
        when(() => getCachedWeather()).thenAnswer((_) async => cairoWeather);
      },
      build: buildCubit,
      act: (cubit) => cubit.loadCachedWeather(),
      expect: () => [
        WeatherCachedOnStartup(weather: cairoWeather),
      ],
      verify: (_) {
        verify(() => getCachedWeather()).called(1);
        verifyNever(() => getCurrentWeather(any()));
      },
    );
  });

  group('input validation', () {
    blocTest<WeatherCubit, WeatherState>(
      'given whitespace, when searched, then invalid input is emitted without '
      'calling the use case',
      build: buildCubit,
      act: (cubit) => cubit.search('   '),
      expect: () => [const WeatherInvalidInput()],
      verify: (_) => verifyNever(() => getCurrentWeather(any())),
    );

    blocTest<WeatherCubit, WeatherState>(
      'given an invalid-input state, when editing starts, then validation is '
      'cleared',
      build: buildCubit,
      seed: () => const WeatherInvalidInput(),
      act: (cubit) => cubit.clearInputValidation(),
      expect: () => [const WeatherInitial()],
    );

    blocTest<WeatherCubit, WeatherState>(
      'given a non-validation state, when editing starts, then no state is '
      'emitted',
      build: buildCubit,
      act: (cubit) => cubit.clearInputValidation(),
      expect: () => <WeatherState>[],
    );
  });

  group('search', () {
    blocTest<WeatherCubit, WeatherState>(
      'given a valid city, when fresh weather returns, then loading and '
      'success are emitted with a trimmed query',
      setUp: () {
        when(
          () => getCurrentWeather('Cairo'),
        ).thenAnswer((_) async => WeatherResult.fresh(cairoWeather));
      },
      build: buildCubit,
      act: (cubit) => cubit.search('  Cairo  '),
      expect: () => [
        const WeatherLoading(submittedQuery: 'Cairo'),
        WeatherSuccess(
          weather: cairoWeather,
          submittedQuery: 'Cairo',
        ),
      ],
      verify: (_) => verify(() => getCurrentWeather('Cairo')).called(1),
    );

    for (final failure in WeatherFailure.values) {
      blocTest<WeatherCubit, WeatherState>(
        'given ${failure.name}, when searched, then loading and a typed error '
        'are emitted',
        setUp: () {
          when(
            () => getCurrentWeather('Cairo'),
          ).thenAnswer((_) async => WeatherResult.failure(failure));
        },
        build: buildCubit,
        act: (cubit) => cubit.search('Cairo'),
        expect: () => [
          const WeatherLoading(submittedQuery: 'Cairo'),
          WeatherError(
            failure: failure,
            submittedQuery: 'Cairo',
          ),
        ],
      );
    }

    blocTest<WeatherCubit, WeatherState>(
      'given cached fallback, when searched, then cached success retains the '
      'failed query and cause',
      setUp: () {
        when(() => getCurrentWeather('London')).thenAnswer(
          (_) async => WeatherResult.cached(
            cairoWeather,
            WeatherFailure.network,
          ),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.search('London'),
      expect: () => [
        const WeatherLoading(submittedQuery: 'London'),
        WeatherCachedFallback(
          weather: cairoWeather,
          failure: WeatherFailure.network,
          submittedQuery: 'London',
        ),
      ],
    );

    blocTest<WeatherCubit, WeatherState>(
      'given invalid-city is incorrectly paired with cached weather, when '
      'searched, then unrelated cache is not displayed',
      setUp: () {
        when(() => getCurrentWeather('Unknown')).thenAnswer(
          (_) async => WeatherResult.cached(
            cairoWeather,
            WeatherFailure.invalidCity,
          ),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.search('Unknown'),
      expect: () => const [
        WeatherLoading(submittedQuery: 'Unknown'),
        WeatherError(
          failure: WeatherFailure.invalidCity,
          submittedQuery: 'Unknown',
        ),
      ],
    );

    blocTest<WeatherCubit, WeatherState>(
      'given the use case throws, when searched, then a service error is '
      'emitted instead of exposing the exception',
      setUp: () {
        when(
          () => getCurrentWeather('Cairo'),
        ).thenThrow(StateError('unexpected'));
      },
      build: buildCubit,
      act: (cubit) => cubit.search('Cairo'),
      expect: () => const [
        WeatherLoading(submittedQuery: 'Cairo'),
        WeatherError(
          failure: WeatherFailure.service,
          submittedQuery: 'Cairo',
        ),
      ],
    );
  });

  test(
    'given a failed valid search, when retried, then the latest city is reused',
    () async {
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
      await cubit.retry();

      verify(() => getCurrentWeather('Cairo')).called(2);
      expect(
        cubit.state,
        WeatherSuccess(weather: cairoWeather, submittedQuery: 'Cairo'),
      );

      await cubit.close();
    },
  );

  test(
    'given no valid search, when retry is requested, then input validation is '
    'emitted without a request',
    () async {
      final cubit = buildCubit();

      await cubit.retry();

      expect(cubit.state, const WeatherInvalidInput());
      verifyNever(() => getCurrentWeather(any()));

      await cubit.close();
    },
  );

  test(
    'given a matching request is loading, when submitted again, then the '
    'duplicate is suppressed',
    () async {
      final response = Completer<WeatherResult>();
      when(() => getCurrentWeather('Cairo')).thenAnswer((_) => response.future);
      final cubit = buildCubit();

      final firstRequest = cubit.search('Cairo');
      await Future<void>.delayed(Duration.zero);
      await cubit.search('Cairo');

      verify(() => getCurrentWeather('Cairo')).called(1);
      response.complete(WeatherResult.fresh(cairoWeather));
      await firstRequest;
      await cubit.close();
    },
  );

  test(
    'given startup cache is pending, when a search completes first, then cache '
    'cannot overwrite the result',
    () async {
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

      expect(
        cubit.state,
        WeatherSuccess(weather: londonWeather, submittedQuery: 'London'),
      );

      await cubit.close();
    },
  );

  test(
    'given two searches are pending, when the older finishes last, then the '
    'newer city remains visible',
    () async {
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

      expect(
        cubit.state,
        WeatherSuccess(weather: londonWeather, submittedQuery: 'London'),
      );

      await cubit.close();
    },
  );

  test(
    'given a search is pending, when the Cubit closes, then its late result is '
    'ignored',
    () async {
      final response = Completer<WeatherResult>();
      when(() => getCurrentWeather('Cairo')).thenAnswer((_) => response.future);
      final cubit = buildCubit();

      final request = cubit.search('Cairo');
      await Future<void>.delayed(Duration.zero);
      await cubit.close();
      response.complete(WeatherResult.fresh(cairoWeather));
      await request;

      expect(cubit.isClosed, isTrue);
    },
  );
}
