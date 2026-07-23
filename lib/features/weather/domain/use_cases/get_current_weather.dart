import '../entities/weather_result.dart';
import '../repositories/weather_repository.dart';

class GetCurrentWeather {
  const GetCurrentWeather(this._repository);

  final WeatherRepository _repository;

  Future<WeatherResult> call(String city) {
    return _repository.getCurrentWeather(city);
  }
}
