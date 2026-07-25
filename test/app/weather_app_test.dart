import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/app.dart';
import 'package:weather_app/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:weather_app/features/weather/presentation/cubit/weather_state.dart';
import 'package:weather_app/features/weather/presentation/pages/weather_page.dart';

class _MockWeatherCubit extends MockCubit<WeatherState>
    implements WeatherCubit {}

class _MockDisposeDependencies extends Mock {
  Future<void> call();
}

void main() {
  late _MockWeatherCubit weatherCubit;
  late _MockDisposeDependencies disposeDependencies;

  setUp(() {
    weatherCubit = _MockWeatherCubit();
    disposeDependencies = _MockDisposeDependencies();
    whenListen(
      weatherCubit,
      const Stream<WeatherState>.empty(),
      initialState: const WeatherInitial(),
    );
    when(() => weatherCubit.loadCachedWeather()).thenAnswer((_) async {});
    when(disposeDependencies.call).thenAnswer((_) async {});
  });

  testWidgets(
    'given the application starts, when its first frame builds, then cached '
    'weather is loaded exactly once',
    (tester) async {
      await tester.pumpWidget(
        WeatherApp(
          weatherCubit: weatherCubit,
          disposeDependencies: disposeDependencies.call,
        ),
      );

      verify(() => weatherCubit.loadCachedWeather()).called(1);
    },
  );

  testWidgets(
    'given the application starts, when built, then WeatherPage is the only '
    'home experience with localization and the light theme',
    (tester) async {
      await tester.pumpWidget(
        WeatherApp(
          weatherCubit: weatherCubit,
          disposeDependencies: disposeDependencies.call,
        ),
      );

      expect(find.byType(WeatherPage), findsOneWidget);
      expect(find.text('Weather App'), findsOneWidget);
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.supportedLocales, contains(const Locale('en')));
      expect(app.theme?.brightness, Brightness.light);
    },
  );

  testWidgets(
    'given the application is mounted, when removed, then its dependencies '
    'are disposed',
    (tester) async {
      await tester.pumpWidget(
        WeatherApp(
          weatherCubit: weatherCubit,
          disposeDependencies: disposeDependencies.call,
        ),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      verify(disposeDependencies.call).called(1);
    },
  );
}
