import '../entities/current_weather.dart';
import '../repositories/weather_repository.dart';

class GetCachedWeather {
  const GetCachedWeather(this._repository);

  final WeatherRepository _repository;

  Future<CurrentWeather?> call() {
    return _repository.getCachedWeather();
  }
}
