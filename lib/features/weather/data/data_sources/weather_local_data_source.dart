import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/current_weather.dart';
import '../models/cached_weather_model.dart';

abstract interface class WeatherLocalDataSource {
  Future<CurrentWeather?> getCachedWeather();

  Future<void> cacheWeather(CurrentWeather weather);
}

final class SqliteWeatherLocalDataSource implements WeatherLocalDataSource {
  const SqliteWeatherLocalDataSource(this._database);

  final Database _database;

  @override
  Future<void> cacheWeather(CurrentWeather weather) async {
    final model = CachedWeatherModel.fromEntity(weather);
    await _database.insert(
      AppDatabase.cachedWeatherTable,
      model.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<CurrentWeather?> getCachedWeather() async {
    final rows = await _database.query(
      AppDatabase.cachedWeatherTable,
      where: 'id = ?',
      whereArgs: const [1],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return CachedWeatherModel.fromMap(rows.first).toEntity();
  }
}
