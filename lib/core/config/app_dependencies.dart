import 'package:http/http.dart' as http;

import '../../features/features.dart';
import '../database/database.dart';
import '../network/network.dart';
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
    // Keep object construction in one composition root so feature classes only
    // receive the dependencies required by their own layer.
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
