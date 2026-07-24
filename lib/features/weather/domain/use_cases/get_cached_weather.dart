import '../entities/entities.dart';
import '../repositories/repositories.dart';

class GetCachedWeather {
  const GetCachedWeather(this._repository);

  final WeatherRepository _repository;

  Future<CurrentWeather?> call() {
    return _repository.getCachedWeather();
  }
}
