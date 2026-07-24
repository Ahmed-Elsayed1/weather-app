import 'dart:developer' as developer;

import '../../../../core/error/network_exception.dart';
import '../../../../core/error/weather_failure.dart';
import '../../domain/entities/current_weather.dart';
import '../../domain/entities/weather_result.dart';
import '../../domain/repositories/weather_repository.dart';
import '../data_sources/weather_local_data_source.dart';
import '../data_sources/weather_remote_data_source.dart';

final class WeatherRepositoryImpl implements WeatherRepository {
  WeatherRepositoryImpl({
    required WeatherRemoteDataSource remoteDataSource,
    required WeatherLocalDataSource localDataSource,
    DateTime Function()? now,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _now = now ?? DateTime.now;

  final WeatherRemoteDataSource _remoteDataSource;
  final WeatherLocalDataSource _localDataSource;
  final DateTime Function() _now;

  @override
  Future<WeatherResult> getCurrentWeather(String city) async {
    try {
      final response = await _remoteDataSource.getCurrentWeather(city);
      final weather = response.toEntity(fetchedAt: _now().toUtc());

      try {
        await _localDataSource.cacheWeather(weather);
      } catch (error, stackTrace) {
        // Live weather remains useful even when the optional cache write fails.
        developer.log(
          'Fresh weather could not be written to the local cache.',
          name: 'weather.repository',
          error: error,
          stackTrace: stackTrace,
        );
      }

      return WeatherResult.fresh(weather);
    } on NetworkException {
      return _cachedOrFailure(WeatherFailure.network);
    } on WeatherRemoteException catch (exception) {
      if (exception.failure == WeatherRemoteFailure.invalidCity) {
        return const WeatherResult.failure(WeatherFailure.invalidCity);
      }
      return _cachedOrFailure(WeatherFailure.service);
    } catch (error, stackTrace) {
      developer.log(
        'Unexpected weather repository failure.',
        name: 'weather.repository',
        error: error,
        stackTrace: stackTrace,
      );
      return _cachedOrFailure(WeatherFailure.service);
    }
  }

  @override
  Future<CurrentWeather?> getCachedWeather() async {
    try {
      return await _localDataSource.getCachedWeather();
    } catch (error, stackTrace) {
      developer.log(
        'Cached weather could not be read.',
        name: 'weather.repository',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<WeatherResult> _cachedOrFailure(WeatherFailure failure) async {
    final cachedWeather = await getCachedWeather();
    if (cachedWeather != null) {
      return WeatherResult.cached(cachedWeather, failure);
    }
    return WeatherResult.failure(failure);
  }
}
