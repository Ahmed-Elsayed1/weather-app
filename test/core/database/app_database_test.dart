import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:weather_app/core/database/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  test(
    'given a fresh database, when version 4 is created, then the complete '
    'cache schema exists',
    () async {
      final database = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: AppDatabase.version,
          onCreate: AppDatabase.createSchema,
        ),
      );
      addTearDown(database.close);

      final columns = await _columnNames(database);

      expect(AppDatabase.version, 4);
      expect(columns, containsAll(_versionFourColumns));
    },
  );

  test(
    'given a version 1 database, when upgraded, then the cache is created and '
    'legacy data is preserved',
    () async {
      await _withTemporaryDatabase((path) async {
        await _createOldDatabase(path, version: 1);

        final database = await _openAtCurrentVersion(path);

        expect(await _columnNames(database), containsAll(_versionFourColumns));
        expect(await _legacyValue(database), 'preserve me');
        await database.close();
      });
    },
  );

  test(
    'given a version 2 cache, when upgraded, then the row and all new columns '
    'are preserved',
    () async {
      await _withTemporaryDatabase((path) async {
        await _createOldDatabase(path, version: 2);

        final database = await _openAtCurrentVersion(path);
        final rows = await database.query(AppDatabase.cachedWeatherTable);

        expect(await _columnNames(database), containsAll(_versionFourColumns));
        expect(rows.single['city_name'], 'Cairo');
        expect(rows.single['condition_code'], isNull);
        expect(rows.single['is_day'], isNull);
        expect(await _legacyValue(database), 'preserve me');
        await database.close();
      });
    },
  );

  test(
    'given a version 3 cache, when upgraded, then the row is preserved and '
    'condition columns are added',
    () async {
      await _withTemporaryDatabase((path) async {
        await _createOldDatabase(path, version: 3);

        final database = await _openAtCurrentVersion(path);
        final rows = await database.query(AppDatabase.cachedWeatherTable);

        expect(await _columnNames(database), containsAll(_versionFourColumns));
        expect(rows.single['city_name'], 'Cairo');
        expect(rows.single['country'], 'Egypt');
        expect(rows.single['condition_code'], isNull);
        expect(rows.single['is_day'], isNull);
        expect(await _legacyValue(database), 'preserve me');
        await database.close();
      });
    },
  );
}

const _versionFourColumns = <String>{
  'id',
  'city_name',
  'country',
  'temperature_c',
  'description',
  'condition_code',
  'is_day',
  'icon_url',
  'feels_like_c',
  'humidity',
  'wind_kph',
  'pressure_mb',
  'observed_at',
  'fetched_at',
};

Future<void> _withTemporaryDatabase(
  Future<void> Function(String path) body,
) async {
  final directory = await Directory.systemTemp.createTemp(
    'weather_database_test_',
  );
  final path = '${directory.path}${Platform.pathSeparator}weather.db';
  try {
    await body(path);
  } finally {
    await directory.delete(recursive: true);
  }
}

Future<void> _createOldDatabase(
  String path, {
  required int version,
}) async {
  final database = await databaseFactoryFfi.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: version,
      onCreate: (database, _) async {
        await database.execute(
          'CREATE TABLE legacy_data (id INTEGER PRIMARY KEY, value TEXT)',
        );
        await database.insert('legacy_data', {'id': 1, 'value': 'preserve me'});
        if (version >= 2) {
          await _createVersionTwoCache(database);
        }
        if (version >= 3) {
          await _addVersionThreeColumns(database);
        }
      },
    ),
  );
  await database.close();
}

Future<void> _createVersionTwoCache(Database database) async {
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
}

Future<void> _addVersionThreeColumns(Database database) async {
  await database.execute(
    'ALTER TABLE ${AppDatabase.cachedWeatherTable} ADD COLUMN country TEXT',
  );
  await database.execute(
    'ALTER TABLE ${AppDatabase.cachedWeatherTable} '
    'ADD COLUMN feels_like_c REAL',
  );
  await database.execute(
    'ALTER TABLE ${AppDatabase.cachedWeatherTable} ADD COLUMN humidity INTEGER',
  );
  await database.execute(
    'ALTER TABLE ${AppDatabase.cachedWeatherTable} ADD COLUMN wind_kph REAL',
  );
  await database.execute(
    'ALTER TABLE ${AppDatabase.cachedWeatherTable} ADD COLUMN pressure_mb REAL',
  );
  await database.execute(
    'ALTER TABLE ${AppDatabase.cachedWeatherTable} ADD COLUMN observed_at TEXT',
  );
  await database.update(
    AppDatabase.cachedWeatherTable,
    {'country': 'Egypt'},
    where: 'id = ?',
    whereArgs: const [1],
  );
}

Future<Database> _openAtCurrentVersion(String path) {
  return databaseFactoryFfi.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: AppDatabase.version,
      onUpgrade: AppDatabase.migrate,
    ),
  );
}

Future<Set<String>> _columnNames(Database database) async {
  final columns = await database.rawQuery(
    'PRAGMA table_info(${AppDatabase.cachedWeatherTable})',
  );
  return columns.map((column) => column['name']).whereType<String>().toSet();
}

Future<String?> _legacyValue(Database database) async {
  final rows = await database.query(
    'legacy_data',
    columns: const ['value'],
    where: 'id = ?',
    whereArgs: const [1],
  );
  return rows.single['value'] as String?;
}
