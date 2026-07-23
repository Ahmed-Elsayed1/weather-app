import '../entities/current_weather.dart';
import '../entities/weather_result.dart';

abstract interface class WeatherRepository {
  Future<WeatherResult> getCurrentWeather(String city);

  Future<CurrentWeather?> getCachedWeather();
}
