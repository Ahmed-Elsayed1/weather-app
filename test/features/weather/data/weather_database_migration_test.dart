import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:weather_app/core/database/app_database.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'version 2 upgrades to version 3 without losing cached weather',
    () async {
      final tempDirectory = await Directory.systemTemp.createTemp(
        'weather_database_migration_',
      );
      final databasePath =
          '${tempDirectory.path}${Platform.pathSeparator}weather.db';

      try {
        final versionTwo = await databaseFactoryFfi.openDatabase(
          databasePath,
          options: OpenDatabaseOptions(
            version: 2,
            onCreate: (database, version) async {
              await database.execute('''
              CREATE TABLE ${AppDatabase.cachedWeatherTable} (
                id INTEGER PRIMARY KEY CHECK (id = 1),
                city_name TEXT NOT NULL,
                temperature_c REAL NOT NULL,
                description TEXT NOT NULL,
                icon_url TEXT,
                fetched_at TEXT NOT NULL
              )
            ''');
              await database.insert(AppDatabase.cachedWeatherTable, {
                'id': 1,
                'city_name': 'Cairo',
                'temperature_c': 26,
                'description': 'Sunny',
                'icon_url': null,
                'fetched_at': '2026-07-22T16:30:00.000Z',
              });
            },
          ),
        );
        await versionTwo.close();

        final versionThree = await databaseFactoryFfi.openDatabase(
          databasePath,
          options: OpenDatabaseOptions(
            version: AppDatabase.version,
            onUpgrade: AppDatabase.migrate,
          ),
        );

        final cachedRows = await versionThree.query(
          AppDatabase.cachedWeatherTable,
        );
        final columns = await versionThree.rawQuery(
          'PRAGMA table_info(${AppDatabase.cachedWeatherTable})',
        );
        final columnNames =
            columns.map((column) => column['name']).whereType<String>().toSet();

        expect(AppDatabase.version, 3);
        expect(cachedRows.single['city_name'], 'Cairo');
        expect(columnNames, contains('country'));
        expect(columnNames, contains('feels_like_c'));
        expect(columnNames, contains('humidity'));
        expect(columnNames, contains('wind_kph'));
        expect(columnNames, contains('pressure_mb'));
        expect(columnNames, contains('observed_at'));

        await versionThree.close();
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    },
  );
}
