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

class _MockRemoteDataSource extends Mock implements WeatherRemoteDataSource {}

class _MockLocalDataSource extends Mock implements WeatherLocalDataSource {}

void main() {
  final response = WeatherApiResponse(
    cityName: 'Cairo',
    country: 'Egypt',
    temperatureCelsius: 26,
    description: 'Sunny',
    conditionCode: 1000,
    isDay: true,
    apiIconUrl: 'https://cdn.weatherapi.com/icon.png',
    feelsLikeCelsius: 28,
    humidityPercent: 40,
    windKph: 18,
    pressureMb: 1015,
    observedAt: DateTime.utc(2026, 7, 22, 15, 41),
  );
  final now = DateTime.utc(2026, 7, 22, 16, 30);
  final cachedWeather = CurrentWeather(
    cityName: 'Cairo',
    country: 'Egypt',
    temperatureCelsius: 24,
    description: 'Cloudy',
    conditionCode: 1006,
    isDay: false,
    apiIconUrl: 'https://cdn.weatherapi.com/cached.png',
    feelsLikeCelsius: 25,
    humidityPercent: 55,
    windKph: 12,
    pressureMb: 1008,
    observedAt: DateTime.utc(2026, 7, 21, 11, 30),
    fetchedAt: DateTime.utc(2026, 7, 21, 12),
  );

  late WeatherRemoteDataSource remoteDataSource;
  late WeatherLocalDataSource localDataSource;
  late WeatherRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(cachedWeather);
  });

  setUp(() {
    remoteDataSource = _MockRemoteDataSource();
    localDataSource = _MockLocalDataSource();
    repository = WeatherRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
      now: () => now,
    );
  });

  test('returns fresh weather and writes it to cache', () async {
    when(
      () => remoteDataSource.getCurrentWeather('Cairo'),
    ).thenAnswer((_) async => response);
    when(() => localDataSource.cacheWeather(any())).thenAnswer((_) async {});

    final result = await repository.getCurrentWeather('Cairo');

    expect(result.type, WeatherResultType.fresh);
    expect(
      result.weather,
      CurrentWeather(
        cityName: 'Cairo',
        country: 'Egypt',
        temperatureCelsius: 26,
        description: 'Sunny',
        conditionCode: 1000,
        isDay: true,
        apiIconUrl: 'https://cdn.weatherapi.com/icon.png',
        feelsLikeCelsius: 28,
        humidityPercent: 40,
        windKph: 18,
        pressureMb: 1015,
        observedAt: DateTime.utc(2026, 7, 22, 15, 41),
        fetchedAt: now,
      ),
    );
    verify(() => localDataSource.cacheWeather(result.weather!)).called(1);
  });

  test('cache write failure does not hide fresh weather', () async {
    when(
      () => remoteDataSource.getCurrentWeather('Cairo'),
    ).thenAnswer((_) async => response);
    when(
      () => localDataSource.cacheWeather(any()),
    ).thenThrow(Exception('disk unavailable'));

    final result = await repository.getCurrentWeather('Cairo');

    expect(result.type, WeatherResultType.fresh);
    expect(result.weather?.cityName, 'Cairo');
  });

  test('network failure returns cached weather when available', () async {
    when(
      () => remoteDataSource.getCurrentWeather('Cairo'),
    ).thenThrow(const NetworkException());
    when(
      () => localDataSource.getCachedWeather(),
    ).thenAnswer((_) async => cachedWeather);

    final result = await repository.getCurrentWeather('Cairo');

    expect(result, WeatherResult.cached(cachedWeather, WeatherFailure.network));
  });

  test('network failure without cache returns network failure', () async {
    when(
      () => remoteDataSource.getCurrentWeather('Cairo'),
    ).thenThrow(const NetworkException());
    when(
      () => localDataSource.getCachedWeather(),
    ).thenAnswer((_) async => null);

    final result = await repository.getCurrentWeather('Cairo');

    expect(result, const WeatherResult.failure(WeatherFailure.network));
  });

  test('invalid city never reads unrelated cached weather', () async {
    when(
      () => remoteDataSource.getCurrentWeather('Invalid'),
    ).thenThrow(const WeatherRemoteException(WeatherRemoteFailure.invalidCity));

    final result = await repository.getCurrentWeather('Invalid');

    expect(result, const WeatherResult.failure(WeatherFailure.invalidCity));
    verifyNever(() => localDataSource.getCachedWeather());
    verifyNever(() => localDataSource.cacheWeather(any()));
  });

  test('service failure is mapped and uses cache when available', () async {
    when(
      () => remoteDataSource.getCurrentWeather('Cairo'),
    ).thenThrow(const WeatherRemoteException(WeatherRemoteFailure.service));
    when(
      () => localDataSource.getCachedWeather(),
    ).thenAnswer((_) async => cachedWeather);

    final result = await repository.getCurrentWeather('Cairo');

    expect(result, WeatherResult.cached(cachedWeather, WeatherFailure.service));
  });

  test('corrupt cache falls back to the original network failure', () async {
    when(
      () => remoteDataSource.getCurrentWeather('Cairo'),
    ).thenThrow(const NetworkException());
    when(
      () => localDataSource.getCachedWeather(),
    ).thenThrow(const FormatException('Invalid cached weather data.'));

    final result = await repository.getCurrentWeather('Cairo');

    expect(result, const WeatherResult.failure(WeatherFailure.network));
  });

  test('corrupt startup cache is treated as unavailable', () async {
    when(
      () => localDataSource.getCachedWeather(),
    ).thenThrow(const FormatException('Invalid cached weather data.'));

    final result = await repository.getCachedWeather();

    expect(result, isNull);
  });
}
