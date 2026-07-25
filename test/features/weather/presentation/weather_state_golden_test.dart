import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/weather_failure.dart';
import 'package:weather_app/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:weather_app/features/weather/presentation/cubit/weather_state.dart';

import '../support/weather_fixtures.dart';
import '../support/weather_widget_harness.dart';

class _MockWeatherCubit extends MockCubit<WeatherState>
    implements WeatherCubit {}

void main() {
  final weather = weatherFixture(
    temperatureCelsius: 28,
    description: 'Sunny',
    conditionCode: 1000,
    isDay: true,
    feelsLikeCelsius: 28,
    observedAt: DateTime(2024, 5, 21, 9, 41),
    fetchedAt: DateTime(2024, 5, 21, 9, 41),
  );

  final cases = <({String name, String fileName, WeatherState state})>[
    (
      name: 'initial',
      fileName: 'initial.png',
      state: const WeatherInitial(),
    ),
    (
      name: 'loading',
      fileName: 'loading.png',
      state: const WeatherLoading(submittedQuery: 'Cairo'),
    ),
    (
      name: 'success',
      fileName: 'success.png',
      state: WeatherSuccess(
        weather: weather,
        submittedQuery: 'Cairo',
      ),
    ),
    (
      name: 'invalid city',
      fileName: 'invalid_city.png',
      state: const WeatherError(
        failure: WeatherFailure.invalidCity,
        submittedQuery: 'Nnnnnn',
      ),
    ),
    (
      name: 'cached',
      fileName: 'cached.png',
      state: WeatherCachedFallback(
        weather: weather,
        failure: WeatherFailure.network,
        submittedQuery: 'Cairo',
      ),
    ),
  ];

  final viewportCases = <({String name, Size size})>[
    (
      name: 'small_phone',
      size: Size(320, 568),
    ),
    (
      name: 'large_phone',
      size: Size(430, 932),
    ),
  ];

  for (final viewportCase in viewportCases) {
    for (final testCase in cases) {
      testWidgets(
        'given ${testCase.name} state on ${viewportCase.name}, when rendered, '
        'then it matches the approved baseline',
        (tester) async {
          const goldenSurface = Key('weather_golden_surface');
          final cubit = _staticCubit(testCase.state);

          await pumpWeatherPage(
            tester,
            cubit: cubit,
            surfaceSize: viewportCase.size,
            repaintBoundaryKey: goldenSurface,
          );
          final currentState = testCase.state;
          if (currentState is WeatherQueryState) {
            await tester.enterText(
              find.byKey(const Key('city_search_field')),
              currentState.submittedQuery,
            );
          }
          if (currentState is WeatherLoading) {
            await tester.pump(const Duration(milliseconds: 100));
          } else {
            await tester.pumpAndSettle();
          }

          await expectLater(
            find.byKey(goldenSurface),
            matchesGoldenFile(
              'goldens/weather_states/${viewportCase.name}/'
              '${testCase.fileName}',
            ),
          );
        },
      );
    }
  }
}

_MockWeatherCubit _staticCubit(WeatherState state) {
  final cubit = _MockWeatherCubit();
  whenListen(cubit, const Stream<WeatherState>.empty(), initialState: state);
  when(() => cubit.clearInputValidation()).thenReturn(null);
  when(() => cubit.retry()).thenAnswer((_) async {});
  return cubit;
}
