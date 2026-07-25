import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/network_exception.dart';
import 'package:weather_app/core/error/weather_failure.dart';
import 'package:weather_app/features/weather/data/data_sources/weather_local_data_source.dart';
import 'package:weather_app/features/weather/data/data_sources/weather_remote_data_source.dart';
import 'package:weather_app/features/weather/data/models/weather_api_response.dart';
import 'package:weather_app/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:weather_app/features/weather/domain/entities/current_weather.dart';
import 'package:weather_app/features/weather/domain/entities/weather_result.dart';

import '../../support/weather_fixtures.dart';

class _MockRemoteDataSource extends Mock implements WeatherRemoteDataSource {}

class _MockLocalDataSource extends Mock implements WeatherLocalDataSource {}

void main() {
  late WeatherRemoteDataSource remoteDataSource;
  late WeatherLocalDataSource localDataSource;
  late WeatherRepositoryImpl repository;
  late WeatherApiResponse response;
  late CurrentWeather cachedWeather;

  setUpAll(() {
    registerFallbackValue(weatherFixture());
  });

  setUp(() {
    response = weatherApiResponseFixture();
    cachedWeather = weatherFixture(
      temperatureCelsius: 24,
      description: 'Cloudy',
      conditionCode: 1006,
      isDay: false,
      fetchedAt: DateTime.utc(2026, 7, 21, 12),
    );
    remoteDataSource = _MockRemoteDataSource();
    localDataSource = _MockLocalDataSource();
    repository = WeatherRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
      now: () => testFetchedAt,
    );
  });

  group('WeatherRepositoryImpl.getCurrentWeather', () {
    test(
      'given a successful response, when fetched, then fresh domain weather is '
      'returned and cached',
      () async {
        when(
          () => remoteDataSource.getCurrentWeather('Cairo'),
        ).thenAnswer((_) async => response);
        when(
          () => localDataSource.cacheWeather(any()),
        ).thenAnswer((_) async {});

        final result = await repository.getCurrentWeather('Cairo');

        expect(result, WeatherResult.fresh(weatherFixture()));
        verify(() => localDataSource.cacheWeather(weatherFixture())).called(1);
      },
    );

    test(
      'given a cache-write failure, when remote weather succeeds, then fresh '
      'weather remains successful',
      () async {
        when(
          () => remoteDataSource.getCurrentWeather('Cairo'),
        ).thenAnswer((_) async => response);
        when(
          () => localDataSource.cacheWeather(any()),
        ).thenThrow(Exception('disk unavailable'));

        final result = await repository.getCurrentWeather('Cairo');

        expect(result, WeatherResult.fresh(weatherFixture()));
      },
    );

    test(
      'given a network failure and cache, when fetched, then cached weather '
      'retains the network cause',
      () async {
        when(
          () => remoteDataSource.getCurrentWeather('Cairo'),
        ).thenThrow(const NetworkException());
        when(
          () => localDataSource.getCachedWeather(),
        ).thenAnswer((_) async => cachedWeather);

        final result = await repository.getCurrentWeather('Cairo');

        expect(
          result,
          WeatherResult.cached(cachedWeather, WeatherFailure.network),
        );
      },
    );

    test(
      'given a network failure without cache, when fetched, then network '
      'failure is returned',
      () async {
        when(
          () => remoteDataSource.getCurrentWeather('Cairo'),
        ).thenThrow(const NetworkException());
        when(
          () => localDataSource.getCachedWeather(),
        ).thenAnswer((_) async => null);

        final result = await repository.getCurrentWeather('Cairo');

        expect(result, const WeatherResult.failure(WeatherFailure.network));
      },
    );

    test(
      'given an invalid city, when fetched, then unrelated cache is never read',
      () async {
        when(
          () => remoteDataSource.getCurrentWeather('Invalid'),
        ).thenThrow(
          const WeatherRemoteException(WeatherRemoteFailure.invalidCity),
        );

        final result = await repository.getCurrentWeather('Invalid');

        expect(
          result,
          const WeatherResult.failure(WeatherFailure.invalidCity),
        );
        verifyNever(() => localDataSource.getCachedWeather());
        verifyNever(() => localDataSource.cacheWeather(any()));
      },
    );

    test(
      'given a service failure and cache, when fetched, then cached weather '
      'retains the service cause',
      () async {
        when(
          () => remoteDataSource.getCurrentWeather('Cairo'),
        ).thenThrow(
          const WeatherRemoteException(WeatherRemoteFailure.service),
        );
        when(
          () => localDataSource.getCachedWeather(),
        ).thenAnswer((_) async => cachedWeather);

        final result = await repository.getCurrentWeather('Cairo');

        expect(
          result,
          WeatherResult.cached(cachedWeather, WeatherFailure.service),
        );
      },
    );

    test(
      'given a service failure without cache, when fetched, then service '
      'failure is returned',
      () async {
        when(
          () => remoteDataSource.getCurrentWeather('Cairo'),
        ).thenThrow(
          const WeatherRemoteException(WeatherRemoteFailure.service),
        );
        when(
          () => localDataSource.getCachedWeather(),
        ).thenAnswer((_) async => null);

        final result = await repository.getCurrentWeather('Cairo');

        expect(result, const WeatherResult.failure(WeatherFailure.service));
      },
    );

    test(
      'given an unexpected remote failure and cache, when fetched, then cached '
      'weather is returned as a service fallback',
      () async {
        when(
          () => remoteDataSource.getCurrentWeather('Cairo'),
        ).thenThrow(StateError('unexpected'));
        when(
          () => localDataSource.getCachedWeather(),
        ).thenAnswer((_) async => cachedWeather);

        final result = await repository.getCurrentWeather('Cairo');

        expect(
          result,
          WeatherResult.cached(cachedWeather, WeatherFailure.service),
        );
      },
    );

    test(
      'given corrupt cache after a network failure, when fetched, then the '
      'original failure is returned',
      () async {
        when(
          () => remoteDataSource.getCurrentWeather('Cairo'),
        ).thenThrow(const NetworkException());
        when(
          () => localDataSource.getCachedWeather(),
        ).thenThrow(const FormatException('invalid cache'));

        final result = await repository.getCurrentWeather('Cairo');

        expect(result, const WeatherResult.failure(WeatherFailure.network));
      },
    );
  });

  group('WeatherRepositoryImpl.getCachedWeather', () {
    test('given cached weather, when read, then it is returned', () async {
      when(
        () => localDataSource.getCachedWeather(),
      ).thenAnswer((_) async => cachedWeather);

      final result = await repository.getCachedWeather();

      expect(result, cachedWeather);
    });

    test(
      'given corrupt cache, when read, then it is treated as unavailable',
      () async {
        when(
          () => localDataSource.getCachedWeather(),
        ).thenThrow(const FormatException('invalid cache'));

        final result = await repository.getCachedWeather();

        expect(result, isNull);
      },
    );
  });
}
