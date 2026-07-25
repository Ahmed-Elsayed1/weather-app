import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/weather_failure.dart';
import 'package:weather_app/features/weather/domain/entities/current_weather.dart';
import 'package:weather_app/features/weather/domain/use_cases/get_cached_weather.dart';
import 'package:weather_app/features/weather/domain/use_cases/get_current_weather.dart';
import 'package:weather_app/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:weather_app/features/weather/presentation/cubit/weather_state.dart';

import '../../support/weather_widget_harness.dart';

class _MockWeatherCubit extends MockCubit<WeatherState>
    implements WeatherCubit {}

class _MockGetCurrentWeather extends Mock implements GetCurrentWeather {}

class _MockGetCachedWeather extends Mock implements GetCachedWeather {}

void main() {
  final weather = CurrentWeather(
    cityName: 'Cairo',
    country: 'Egypt',
    temperatureCelsius: 28,
    description: 'Sunny',
    conditionCode: 1000,
    isDay: true,
    apiIconUrl: 'https://cdn.weatherapi.com/weather/64x64/day/113.png',
    feelsLikeCelsius: 28,
    humidityPercent: 40,
    windKph: 18,
    pressureMb: 1015,
    observedAt: DateTime.utc(2024, 5, 21, 6, 41),
    fetchedAt: DateTime.utc(2026, 7, 22, 16, 30),
  );

  testWidgets('shows the city field, Search button, and empty state', (
    tester,
  ) async {
    final cubit = _mockCubit(const WeatherInitial());

    await pumpWeatherPage(tester, cubit: cubit);

    expect(find.text('Weather App'), findsOneWidget);
    expect(find.byKey(const Key('city_search_field')), findsOneWidget);
    expect(find.byKey(const Key('weather_search_button')), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(
        find.byKey(const Key('weather_search_illustration')), findsOneWidget);
    expect(find.text('Search for a city'), findsOneWidget);
    expect(
      find.text('Enter a city name to see the current weather.'),
      findsOneWidget,
    );
  });

  testWidgets('Search button submits the city through the Cubit', (
    tester,
  ) async {
    final cubit = _mockCubit(const WeatherInitial());
    when(() => cubit.search(any())).thenAnswer((_) async {});

    await pumpWeatherPage(tester, cubit: cubit);
    await tester.enterText(find.byKey(const Key('city_search_field')), 'Cairo');
    await tester.tap(find.byKey(const Key('weather_search_button')));
    await tester.pump();

    verify(() => cubit.search('Cairo')).called(1);
  });

  testWidgets('keyboard Search submits the city through the Cubit', (
    tester,
  ) async {
    final cubit = _mockCubit(const WeatherInitial());
    when(() => cubit.search(any())).thenAnswer((_) async {});

    await pumpWeatherPage(tester, cubit: cubit);
    await tester.enterText(find.byKey(const Key('city_search_field')), 'Cairo');
    await tester.tap(find.byKey(const Key('city_search_field')));
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    verify(() => cubit.search('Cairo')).called(1);
  });

  testWidgets('clear icon clears the field and field validation', (
    tester,
  ) async {
    final getCurrentWeather = _MockGetCurrentWeather();
    final getCachedWeather = _MockGetCachedWeather();
    final cubit = WeatherCubit(
      getCurrentWeather: getCurrentWeather,
      getCachedWeather: getCachedWeather,
    );
    addTearDown(cubit.close);

    await pumpWeatherPage(tester, cubit: cubit);
    await tester.tap(find.byKey(const Key('weather_search_button')));
    await tester.pump();

    expect(find.text('Please enter a city name.'), findsOneWidget);
    verifyNever(() => getCurrentWeather(any()));

    await tester.enterText(find.byKey(const Key('city_search_field')), 'Cairo');
    await tester.pump();

    expect(find.text('Please enter a city name.'), findsNothing);
    expect(find.byKey(const Key('city_search_clear_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('city_search_clear_button')));
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(const Key('city_search_field')),
    );
    expect(field.controller?.text, isEmpty);
  });

  testWidgets('loading keeps the search form visible and shows progress', (
    tester,
  ) async {
    final cubit = _mockCubit(
      const WeatherLoading(submittedQuery: 'Cairo'),
    );

    await pumpWeatherPage(tester, cubit: cubit);

    expect(find.byKey(const Key('city_search_field')), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.byKey(const Key('weather_loading_indicator')), findsOneWidget);
    expect(find.text('Fetching weather data...'), findsOneWidget);
    expect(find.text('Please wait'), findsOneWidget);
    expect(find.text('Tip'), findsOneWidget);
    expect(
      find.text('Make sure the city name is spelled correctly.'),
      findsOneWidget,
    );
  });

  testWidgets('loading suppresses duplicates but permits a different city', (
    tester,
  ) async {
    final cubit = _mockCubit(
      const WeatherLoading(submittedQuery: 'Cairo'),
    );
    when(() => cubit.search(any())).thenAnswer((_) async {});

    await pumpWeatherPage(tester, cubit: cubit);
    await tester.enterText(find.byKey(const Key('city_search_field')), 'Cairo');
    await tester.pump();

    FilledButton button = tester.widget(
      find.byKey(const Key('weather_search_button')),
    );
    expect(button.onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('city_search_field')),
      'London',
    );
    await tester.pump();

    button = tester.widget(find.byKey(const Key('weather_search_button')));
    expect(button.onPressed, isNotNull);
    await tester.tap(find.byKey(const Key('weather_search_button')));
    await tester.pump();

    verify(() => cubit.search('London')).called(1);
  });

  testWidgets('success displays the reference weather details', (tester) async {
    final cubit = _mockCubit(
      WeatherSuccess(
        weather: weather,
        submittedQuery: 'Cairo',
      ),
    );

    await pumpWeatherPage(tester, cubit: cubit);

    expect(find.byKey(const Key('current_weather_card')), findsOneWidget);
    expect(find.text('Cairo'), findsOneWidget);
    expect(find.text('Egypt'), findsOneWidget);
    expect(find.text('28°C'), findsOneWidget);
    expect(find.text('Sunny'), findsOneWidget);
    expect(find.text('Feels like 28°C'), findsOneWidget);
    expect(find.text('Humidity'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('Wind'), findsOneWidget);
    expect(find.text('18 km/h'), findsOneWidget);
    expect(find.text('Pressure'), findsOneWidget);
    expect(find.text('1015 mb'), findsOneWidget);
    expect(find.text('Last updated'), findsOneWidget);
    expect(find.byKey(const Key('weather_condition_image')), findsOneWidget);
    expect(find.text('Data updated'), findsOneWidget);
    expect(find.text('Latest weather information'), findsOneWidget);
  });

  testWidgets('missing icon URL displays a stable fallback', (tester) async {
    final cubit = _mockCubit(
      WeatherSuccess(
        weather: weather.copyWith(
          conditionCode: -1,
          clearApiIconUrl: true,
        ),
        submittedQuery: 'Cairo',
      ),
    );

    await pumpWeatherPage(tester, cubit: cubit);

    expect(find.byKey(const Key('weather_condition_fallback')), findsOneWidget);
  });

  testWidgets(
    'missing optional weather metrics keep the required result readable',
    (tester) async {
      final cubit = _mockCubit(
        WeatherSuccess(
          weather: weather.copyWith(
            clearCountry: true,
            clearFeelsLikeCelsius: true,
            clearHumidityPercent: true,
            clearWindKph: true,
            clearPressureMb: true,
            clearObservedAt: true,
          ),
          submittedQuery: 'Cairo',
        ),
      );

      await pumpWeatherPage(tester, cubit: cubit);

      expect(find.byKey(const Key('current_weather_card')), findsOneWidget);
      expect(find.text('Sunny'), findsOneWidget);
      expect(find.text('Humidity'), findsNothing);
      expect(find.text('Wind'), findsNothing);
      expect(find.text('Pressure'), findsNothing);
      expect(find.textContaining('Feels like'), findsNothing);
      expect(find.text('Last updated'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('invalid city displays attempted-city guidance', (
    tester,
  ) async {
    final cubit = _mockCubit(
      const WeatherError(
        failure: WeatherFailure.invalidCity,
        submittedQuery: 'Nnnnnn',
      ),
    );

    await pumpWeatherPage(tester, cubit: cubit);

    expect(find.text('City not found'), findsOneWidget);
    expect(
      find.text('We couldn\'t find weather data for "Nnnnnn".'),
      findsOneWidget,
    );
    expect(
      find.text('Please check the spelling and try again.'),
      findsOneWidget,
    );
    expect(
      find.text('Try a valid city name like Cairo, London, New York.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('weather_retry_button')), findsNothing);
  });

  testWidgets('network failure displays a Retry action', (tester) async {
    final cubit = _mockCubit(
      const WeatherError(
        failure: WeatherFailure.network,
        submittedQuery: 'Cairo',
      ),
    );

    await pumpWeatherPage(tester, cubit: cubit);

    expect(find.text('Request failed'), findsOneWidget);
    expect(
      find.text(
        'Unable to load weather. Check your internet connection and try again.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('weather_retry_button')), findsOneWidget);
  });

  testWidgets('service failure displays the API error and Retry action', (
    tester,
  ) async {
    final cubit = _mockCubit(
      const WeatherError(
        failure: WeatherFailure.service,
        submittedQuery: 'Cairo',
      ),
    );

    await pumpWeatherPage(tester, cubit: cubit);

    expect(find.text('Weather unavailable'), findsOneWidget);
    expect(
      find.text('The weather service is unavailable. Please try again.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('weather_retry_button')), findsOneWidget);
  });

  testWidgets('Retry button delegates to the Cubit retry action', (
    tester,
  ) async {
    final cubit = _mockCubit(
      const WeatherError(
        failure: WeatherFailure.network,
        submittedQuery: 'Cairo',
      ),
    );

    await pumpWeatherPage(tester, cubit: cubit);
    await tester.tap(find.byKey(const Key('weather_retry_button')));
    await tester.pump();

    verify(() => cubit.retry()).called(1);
  });

  testWidgets('cached result is labelled and includes a timestamp', (
    tester,
  ) async {
    final cubit = _mockCubit(
      WeatherCachedFallback(
        weather: weather,
        failure: WeatherFailure.network,
        submittedQuery: 'Cairo',
      ),
    );

    await pumpWeatherPage(tester, cubit: cubit);

    expect(find.byKey(const Key('cached_weather_banner')), findsOneWidget);
    expect(find.text('Offline Mode'), findsOneWidget);
    expect(find.text('Showing last saved data'), findsOneWidget);
    expect(find.text('Offline Data'), findsOneWidget);
    expect(find.textContaining('Last updated:'), findsOneWidget);
    expect(find.text('Cairo'), findsOneWidget);
  });

  for (final testCase in <({String name, Size size, double textScale})>[
    (name: 'small portrait', size: const Size(320, 568), textScale: 1),
    (name: 'standard phone', size: const Size(390, 844), textScale: 1),
    (name: 'tablet portrait', size: const Size(768, 1024), textScale: 1),
    (name: 'phone landscape', size: const Size(700, 360), textScale: 1),
    (name: 'desktop viewport', size: const Size(1280, 800), textScale: 1),
    (name: 'large text', size: const Size(390, 844), textScale: 2),
  ]) {
    testWidgets('does not overflow on ${testCase.name}', (tester) async {
      final cubit = _mockCubit(
        WeatherSuccess(
          weather: weather.copyWith(
            cityName: 'A Very Long Example City Name That Must Wrap',
            description:
                'A long weather condition description that remains readable',
          ),
          submittedQuery: 'A Very Long Example City Name That Must Wrap',
        ),
      );

      await pumpWeatherPage(
        tester,
        cubit: cubit,
        surfaceSize: testCase.size,
        textScale: testCase.textScale,
      );

      expect(find.byKey(const Key('weather_search_button')), findsOneWidget);
      expect(find.byKey(const Key('current_weather_card')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

_MockWeatherCubit _mockCubit(WeatherState state) {
  final cubit = _MockWeatherCubit();
  whenListen(cubit, const Stream<WeatherState>.empty(), initialState: state);
  when(() => cubit.clearInputValidation()).thenReturn(null);
  when(() => cubit.retry()).thenAnswer((_) async {});
  return cubit;
}
