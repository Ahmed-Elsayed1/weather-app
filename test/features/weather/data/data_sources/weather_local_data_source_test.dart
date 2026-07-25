import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:weather_app/core/database/app_database.dart';
import 'package:weather_app/features/weather/data/data_sources/weather_local_data_source.dart';

import '../../support/weather_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Database database;
  late SqliteWeatherLocalDataSource dataSource;

  setUp(() async {
    database = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: AppDatabase.version,
        onCreate: AppDatabase.createSchema,
      ),
    );
    dataSource = SqliteWeatherLocalDataSource(database);
  });

  tearDown(() => database.close());

  group('SqliteWeatherLocalDataSource', () {
    test(
      'given an empty database, when cache is read, then no weather is '
      'returned',
      () async {
        final result = await dataSource.getCachedWeather();

        expect(result, isNull);
      },
    );

    test(
      'given complete weather, when cached and read, then every field is '
      'restored',
      () async {
        final weather = weatherFixture();

        await dataSource.cacheWeather(weather);
        final result = await dataSource.getCachedWeather();

        expect(result, weather);
      },
    );

    test(
      'given an existing cache row, when newer weather is cached, then the '
      'single row is replaced',
      () async {
        await dataSource.cacheWeather(weatherFixture());
        final london = weatherFixture(
          cityName: 'London',
          country: 'United Kingdom',
          temperatureCelsius: 18,
          description: 'Cloudy',
          conditionCode: 1006,
          isDay: false,
        );

        await dataSource.cacheWeather(london);

        final rows = await database.query(AppDatabase.cachedWeatherTable);
        expect(rows, hasLength(1));
        expect(await dataSource.getCachedWeather(), london);
      },
    );
  });
}
