import '../entities/entities.dart';

abstract interface class WeatherRepository {
  Future<WeatherResult> getCurrentWeather(String city);

  Future<CurrentWeather?> getCachedWeather();
}
