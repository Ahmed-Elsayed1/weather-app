import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/weather_failure.dart';
import 'package:weather_app/features/weather/domain/entities/current_weather.dart';
import 'package:weather_app/features/weather/domain/entities/weather_result.dart';
import 'package:weather_app/features/weather/domain/use_cases/get_cached_weather.dart';
import 'package:weather_app/features/weather/domain/use_cases/get_current_weather.dart';
import 'package:weather_app/features/weather/presentation/cubit/weather_cubit.dart';

import '../../support/weather_fixtures.dart';
import '../../support/weather_widget_harness.dart';

class _MockGetCurrentWeather extends Mock implements GetCurrentWeather {}

class _MockGetCachedWeather extends Mock implements GetCachedWeather {}

void main() {
  late _MockGetCurrentWeather getCurrentWeather;
  late _MockGetCachedWeather getCachedWeather;

  WeatherCubit buildCubit() {
    final cubit = WeatherCubit(
      getCurrentWeather: getCurrentWeather,
      getCachedWeather: getCachedWeather,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  setUp(() {
    getCurrentWeather = _MockGetCurrentWeather();
    getCachedWeather = _MockGetCachedWeather();
    when(() => getCachedWeather()).thenAnswer((_) async => null);
  });

  testWidgets(
    'given an empty field, when Search is pressed, then field validation '
    'appears without a request',
    (tester) async {
      final cubit = buildCubit();
      await pumpWeatherPage(tester, cubit: cubit);

      await tester.tap(find.byKey(const Key('weather_search_button')));
      await tester.pump();

      expect(find.text('Please enter a city name.'), findsOneWidget);
      verifyNever(() => getCurrentWeather(any()));
    },
  );

  testWidgets(
    'given a valid city, when fresh weather completes, then the page moves '
    'from loading to success',
    (tester) async {
      final response = Completer<WeatherResult>();
      when(
        () => getCurrentWeather('Cairo'),
      ).thenAnswer((_) => response.future);
      final cubit = buildCubit();
      await pumpWeatherPage(tester, cubit: cubit);

      await _searchFor(tester, 'Cairo');

      expect(find.text('Fetching weather data...'), findsOneWidget);
      response.complete(WeatherResult.fresh(weatherFixture()));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const Key('current_weather_card')),
          matching: find.text('Cairo'),
        ),
        findsOneWidget,
      );
      expect(find.text('26.5°C'), findsOneWidget);
      expect(find.text('Partly cloudy'), findsOneWidget);
    },
  );

  testWidgets(
    'given an invalid city result, when Search completes, then attempted-city '
    'guidance is shown',
    (tester) async {
      when(() => getCurrentWeather('Unknown')).thenAnswer(
        (_) async => const WeatherResult.failure(WeatherFailure.invalidCity),
      );
      final cubit = buildCubit();
      await pumpWeatherPage(tester, cubit: cubit);

      await _searchFor(tester, 'Unknown');
      await tester.pumpAndSettle();

      expect(find.text('City not found'), findsOneWidget);
      expect(
        find.text('We couldn\'t find weather data for "Unknown".'),
        findsOneWidget,
      );
    },
  );

  for (final failure in <WeatherFailure>[
    WeatherFailure.network,
    WeatherFailure.service,
  ]) {
    testWidgets(
      'given ${failure.name} failure, when Search completes, then a retryable '
      'error is shown',
      (tester) async {
        when(() => getCurrentWeather('Cairo')).thenAnswer(
          (_) async => WeatherResult.failure(failure),
        );
        final cubit = buildCubit();
        await pumpWeatherPage(tester, cubit: cubit);

        await _searchFor(tester, 'Cairo');
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('weather_retry_button')),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets(
    'given a failed search, when Retry is pressed, then the city is reused and '
    'fresh weather is displayed',
    (tester) async {
      var requestCount = 0;
      when(() => getCurrentWeather('Cairo')).thenAnswer((_) async {
        requestCount++;
        if (requestCount == 1) {
          return const WeatherResult.failure(WeatherFailure.network);
        }
        return WeatherResult.fresh(weatherFixture());
      });
      final cubit = buildCubit();
      await pumpWeatherPage(tester, cubit: cubit);
      await _searchFor(tester, 'Cairo');
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('weather_retry_button')));
      await tester.pumpAndSettle();

      verify(() => getCurrentWeather('Cairo')).called(2);
      expect(
        find.descendant(
          of: find.byKey(const Key('current_weather_card')),
          matching: find.text('Cairo'),
        ),
        findsOneWidget,
      );
      final field = tester.widget<TextField>(
        find.byKey(const Key('city_search_field')),
      );
      expect(field.controller?.text, 'Cairo');
    },
  );

  testWidgets(
    'given cached fallback, when Search completes, then offline data remains '
    'visible and labelled',
    (tester) async {
      when(() => getCurrentWeather('London')).thenAnswer(
        (_) async => WeatherResult.cached(
          weatherFixture(),
          WeatherFailure.network,
        ),
      );
      final cubit = buildCubit();
      await pumpWeatherPage(tester, cubit: cubit);

      await _searchFor(tester, 'London');
      await tester.pumpAndSettle();

      expect(find.text('Offline Mode'), findsOneWidget);
      expect(find.text('Cairo'), findsOneWidget);
      expect(find.text('Offline Data'), findsOneWidget);
    },
  );

  testWidgets(
    'given startup cache and an untouched field, when cache loads, then its '
    'city populates the field',
    (tester) async {
      when(
        () => getCachedWeather(),
      ).thenAnswer((_) async => weatherFixture());
      final cubit = buildCubit();
      await pumpWeatherPage(tester, cubit: cubit);

      await cubit.loadCachedWeather();
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(
        find.byKey(const Key('city_search_field')),
      );
      expect(field.controller?.text, 'Cairo');
    },
  );

  testWidgets(
    'given startup cache is delayed, when the user edits first, then cached '
    'city never overwrites the field',
    (tester) async {
      final cache = Completer<CurrentWeather?>();
      when(() => getCachedWeather()).thenAnswer((_) => cache.future);
      final cubit = buildCubit();
      await pumpWeatherPage(tester, cubit: cubit);

      final load = cubit.loadCachedWeather();
      await tester.enterText(
        find.byKey(const Key('city_search_field')),
        'London',
      );
      cache.complete(weatherFixture());
      await load;
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(
        find.byKey(const Key('city_search_field')),
      );
      expect(field.controller?.text, 'London');
    },
  );
}

Future<void> _searchFor(WidgetTester tester, String city) async {
  await tester.enterText(find.byKey(const Key('city_search_field')), city);
  await tester.tap(find.byKey(const Key('weather_search_button')));
  await tester.pump();
}
