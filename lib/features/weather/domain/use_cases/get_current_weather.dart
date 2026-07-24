import '../entities/entities.dart';
import '../repositories/repositories.dart';

class GetCurrentWeather {
  const GetCurrentWeather(this._repository);

  final WeatherRepository _repository;

  Future<WeatherResult> call(String city) {
    return _repository.getCurrentWeather(city);
  }
}
