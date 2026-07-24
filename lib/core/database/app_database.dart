import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static const int version = 4;
  static const String cachedWeatherTable = 'cached_current_weather';
  static const String _fileName = 'weather_app.db';

  Database? _database;

  Future<Database> open() async {
    final existingDatabase = _database;
    if (existingDatabase != null) {
      return existingDatabase;
    }

    final documentsDirectory = await getApplicationDocumentsDirectory();
    final databasePath = p.join(documentsDirectory.path, _fileName);
    final database = await openDatabase(
      databasePath,
      version: version,
      onCreate: createSchema,
      onUpgrade: migrate,
    );
    _database = database;
    return database;
  }

  static Future<void> createSchema(
    DatabaseExecutor database,
    int version,
  ) async {
    // A fixed primary key makes the table an explicit one-row cache.
    await database.execute('''
      CREATE TABLE IF NOT EXISTS $cachedWeatherTable (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        city_name TEXT NOT NULL,
        country TEXT,
        temperature_c REAL NOT NULL,
        description TEXT NOT NULL,
        condition_code INTEGER,
        is_day INTEGER,
        icon_url TEXT,
        feels_like_c REAL,
        humidity INTEGER,
        wind_kph REAL,
        pressure_mb REAL,
        observed_at TEXT,
        fetched_at TEXT NOT NULL
      )
    ''');
  }

  static Future<void> migrate(
    Database database,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2 && newVersion >= 2) {
      // Create the feature-owned table without touching any legacy tables.
      await createSchema(database, newVersion);
    }
    if (oldVersion < 3 && newVersion >= 3) {
      // Nullable columns preserve cache rows written by database version 2.
      await _addVersionThreeColumns(database);
    }
    if (oldVersion < 4 && newVersion >= 4) {
      // Old rows remain valid and fall back to their saved WeatherAPI icon.
      await _addVersionFourColumns(database);
    }
  }

  static Future<void> _addVersionThreeColumns(Database database) async {
    await createSchema(database, version);
    final existingColumns = await _columnNames(database);

    Future<void> addColumn(String name, String definition) async {
      if (existingColumns.contains(name)) {
        return;
      }
      await database.execute(
        'ALTER TABLE $cachedWeatherTable ADD COLUMN $name $definition',
      );
    }

    await addColumn('country', 'TEXT');
    await addColumn('feels_like_c', 'REAL');
    await addColumn('humidity', 'INTEGER');
    await addColumn('wind_kph', 'REAL');
    await addColumn('pressure_mb', 'REAL');
    await addColumn('observed_at', 'TEXT');
  }

  static Future<void> _addVersionFourColumns(Database database) async {
    await createSchema(database, version);
    final existingColumns = await _columnNames(database);

    if (!existingColumns.contains('condition_code')) {
      await database.execute(
        'ALTER TABLE $cachedWeatherTable ADD COLUMN condition_code INTEGER',
      );
    }
    if (!existingColumns.contains('is_day')) {
      await database.execute(
        'ALTER TABLE $cachedWeatherTable ADD COLUMN is_day INTEGER',
      );
    }
  }

  static Future<Set<String>> _columnNames(Database database) async {
    final rows =
        await database.rawQuery('PRAGMA table_info($cachedWeatherTable)');
    return rows.map((row) => row['name']).whereType<String>().toSet();
  }

  Future<void> close() async {
    final database = _database;
    if (database == null) {
      return;
    }
    await database.close();
    _database = null;
  }
}
