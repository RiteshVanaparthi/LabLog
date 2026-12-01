import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _db;

  Future<Database> get database async => _db ??= await _open();
  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'lablog.db');
    return openDatabase(
      path,
      version: 4,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await createSchema(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE experiments ADD COLUMN tags TEXT');
        }
        if (oldVersion < 3) {
          await db.execute(
            '''CREATE TABLE measurements (id INTEGER PRIMARY KEY AUTOINCREMENT, observation_id INTEGER NOT NULL, name TEXT NOT NULL, value REAL NOT NULL, unit TEXT, FOREIGN KEY (observation_id) REFERENCES observations(id) ON DELETE CASCADE)''',
          );
          await db.execute(
            'CREATE INDEX idx_measurements_observation ON measurements(observation_id)',
          );
          await db.execute(
            '''INSERT INTO measurements(observation_id, name, value, unit) SELECT id, measurement_name, measurement_value, measurement_unit FROM observations WHERE measurement_name IS NOT NULL AND measurement_value IS NOT NULL''',
          );
        }
        if (oldVersion < 4) {
          await db.execute(
            'ALTER TABLE observations ADD COLUMN photo_path TEXT',
          );
        }
      },
    );
  }

  static Future<void> createSchema(DatabaseExecutor db) async {
    await db.execute(
      '''CREATE TABLE experiments (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, subject TEXT NOT NULL, objective TEXT NOT NULL, hypothesis TEXT, procedure TEXT, conclusion TEXT, status TEXT NOT NULL DEFAULT 'ongoing', created_at TEXT NOT NULL, updated_at TEXT NOT NULL, tags TEXT)''',
    );
    await db.execute(
      '''CREATE TABLE observations (id INTEGER PRIMARY KEY AUTOINCREMENT, experiment_id INTEGER NOT NULL, observed_at TEXT NOT NULL, note TEXT, measurement_name TEXT, measurement_value REAL, measurement_unit TEXT, FOREIGN KEY (experiment_id) REFERENCES experiments(id) ON DELETE CASCADE)''',
    );
    await db.execute('ALTER TABLE observations ADD COLUMN photo_path TEXT');
    await db.execute(
      'CREATE INDEX idx_experiments_updated ON experiments(updated_at)',
    );
    await db.execute(
      'CREATE INDEX idx_observations_experiment ON observations(experiment_id)',
    );
    await db.execute(
      '''CREATE TABLE measurements (id INTEGER PRIMARY KEY AUTOINCREMENT, observation_id INTEGER NOT NULL, name TEXT NOT NULL, value REAL NOT NULL, unit TEXT, FOREIGN KEY (observation_id) REFERENCES observations(id) ON DELETE CASCADE)''',
    );
    await db.execute(
      'CREATE INDEX idx_measurements_observation ON measurements(observation_id)',
    );
  }
}
