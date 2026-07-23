import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static const int version = 2;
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
    await database.execute('''
      CREATE TABLE IF NOT EXISTS $cachedWeatherTable (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        city_name TEXT NOT NULL,
        temperature_c REAL NOT NULL,
        description TEXT NOT NULL,
        icon_url TEXT,
        fetched_at TEXT NOT NULL
      )
    ''');
  }

  static Future<void> migrate(
    Database database,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < version && newVersion >= version) {
      // Existing tables are intentionally left untouched during upgrades.
      await createSchema(database, newVersion);
    }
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
