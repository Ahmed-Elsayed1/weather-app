import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_app/features/weather/domain/use_cases/get_cached_weather.dart';

import '../../support/weather_fixtures.dart';

class _MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  test(
    'given cached weather, when the use case runs, then it returns the '
    'repository value',
    () async {
      final repository = _MockWeatherRepository();
      final expected = weatherFixture();
      when(
        () => repository.getCachedWeather(),
      ).thenAnswer((_) async => expected);
      final useCase = GetCachedWeather(repository);

      final result = await useCase();

      expect(result, expected);
      verify(() => repository.getCachedWeather()).called(1);
    },
  );
}
