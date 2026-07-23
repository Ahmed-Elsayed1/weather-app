import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:weather_app/core/database/app_database.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'version 1 upgrades to version 2 without dropping existing tables',
    () async {
      final tempDirectory = await Directory.systemTemp.createTemp(
        'weather_database_migration_',
      );
      final databasePath =
          '${tempDirectory.path}${Platform.pathSeparator}weather.db';

      try {
        final versionOne = await databaseFactoryFfi.openDatabase(
          databasePath,
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: (database, version) async {
              await database.execute('''
              CREATE TABLE sync_metadata (
                key TEXT PRIMARY KEY,
                value TEXT
              )
            ''');
              await database.insert('sync_metadata', {
                'key': 'existing',
                'value': 'preserved',
              });
            },
          ),
        );
        await versionOne.close();

        final versionTwo = await databaseFactoryFfi.openDatabase(
          databasePath,
          options: OpenDatabaseOptions(
            version: AppDatabase.version,
            onUpgrade: AppDatabase.migrate,
          ),
        );

        final legacyRows = await versionTwo.query('sync_metadata');
        final weatherTables = await versionTwo.rawQuery(
          'SELECT name FROM sqlite_master WHERE type = ? AND name = ?',
          ['table', AppDatabase.cachedWeatherTable],
        );

        expect(legacyRows, [
          {'key': 'existing', 'value': 'preserved'},
        ]);
        expect(weatherTables, isNotEmpty);

        await versionTwo.close();
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    },
  );
}
