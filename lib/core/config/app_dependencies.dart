import 'package:http/http.dart' as http;

import '../../features/weather/data/data_sources/weather_local_data_source.dart';
import '../../features/weather/data/data_sources/weather_remote_data_source.dart';
import '../../features/weather/data/repositories/weather_repository_impl.dart';
import '../../features/weather/domain/use_cases/get_cached_weather.dart';
import '../../features/weather/domain/use_cases/get_current_weather.dart';
import '../../features/weather/presentation/cubit/weather_cubit.dart';
import '../database/app_database.dart';
import '../network/network_client.dart';
import 'app_config.dart';

final class AppDependencies {
  AppDependencies._({
    required AppDatabase database,
    required NetworkClient networkClient,
    required this.weatherCubit,
  })  : _database = database,
        _networkClient = networkClient;

  final AppDatabase _database;
  final NetworkClient _networkClient;
  final WeatherCubit weatherCubit;

  static Future<AppDependencies> create(AppConfig config) async {
    final databaseService = AppDatabase();
    final database = await databaseService.open();
    final networkClient = HttpNetworkClient(
      client: http.Client(),
      requestTimeout: config.requestTimeout,
    );
    final localDataSource = SqliteWeatherLocalDataSource(database);
    final remoteDataSource = WeatherApiRemoteDataSource(
      client: networkClient,
      apiKey: config.weatherApiKey,
      baseUrl: config.weatherApiBaseUrl,
    );
    final repository = WeatherRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
    );
    final weatherCubit = WeatherCubit(
      getCurrentWeather: GetCurrentWeather(repository),
      getCachedWeather: GetCachedWeather(repository),
    );

    return AppDependencies._(
      database: databaseService,
      networkClient: networkClient,
      weatherCubit: weatherCubit,
    );
  }

  Future<void> dispose() async {
    await weatherCubit.close();
    _networkClient.close();
    await _database.close();
  }
}
