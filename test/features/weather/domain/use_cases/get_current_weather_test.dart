import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/features/weather/domain/entities/weather_result.dart';
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_app/features/weather/domain/use_cases/get_current_weather.dart';

import '../../support/weather_fixtures.dart';

class _MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  test(
    'given a city, when the use case runs, then it returns the repository '
    'result for that exact city',
    () async {
      final repository = _MockWeatherRepository();
      final expected = WeatherResult.fresh(weatherFixture());
      when(
        () => repository.getCurrentWeather('Cairo'),
      ).thenAnswer((_) async => expected);
      final useCase = GetCurrentWeather(repository);

      final result = await useCase('Cairo');

      expect(result, expected);
      verify(() => repository.getCurrentWeather('Cairo')).called(1);
    },
  );
}
