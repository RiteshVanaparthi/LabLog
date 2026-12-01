import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:lablog/core/database/app_database.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'upgrades versions 1 through 3 and preserves measurement data',
    () async {
      for (final oldVersion in [1, 2, 3]) {
        final directory = await Directory.systemTemp.createTemp(
          'lablog-migration-test-',
        );
        final path = p.join(directory.path, 'lablog.db');
        Database? database;
        try {
          database = await databaseFactoryFfi.openDatabase(
            path,
            options: OpenDatabaseOptions(
              version: oldVersion,
              onCreate: (db, _) => _createLegacySchema(db, oldVersion),
              onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
            ),
          );
          await database.close();
          database = null;
          database = await databaseFactoryFfi.openDatabase(
            path,
            options: OpenDatabaseOptions(
              version: 4,
              onCreate: (db, _) => AppDatabase.createSchema(db),
              onUpgrade: AppDatabase.upgradeSchema,
              onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
            ),
          );

          final experimentColumns = await database.rawQuery(
            'PRAGMA table_info(experiments)',
          );
          final observationColumns = await database.rawQuery(
            'PRAGMA table_info(observations)',
          );
          expect(
            experimentColumns.map((column) => column['name']),
            contains('tags'),
          );
          expect(
            observationColumns.map((column) => column['name']),
            contains('photo_path'),
          );
          final experiment = (await database.query('experiments')).single;
          expect(experiment['tags'], oldVersion == 1 ? isNull : 'legacy');

          final measurements = await database.query('measurements');
          expect(measurements, hasLength(oldVersion == 3 ? 2 : 1));
          expect(measurements.first['name'], 'Load');
          expect(measurements.first['value'], 12.5);
        } finally {
          await database?.close();
          await directory.delete(recursive: true);
        }
      }
    },
  );
}

Future<void> _createLegacySchema(DatabaseExecutor db, int version) async {
  final tagsColumn = version >= 2 ? ', tags TEXT' : '';
  await db.execute(
    '''CREATE TABLE experiments (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, subject TEXT NOT NULL, objective TEXT NOT NULL, hypothesis TEXT, procedure TEXT, conclusion TEXT, status TEXT NOT NULL DEFAULT 'ongoing', created_at TEXT NOT NULL, updated_at TEXT NOT NULL$tagsColumn)''',
  );
  await db.execute(
    '''CREATE TABLE observations (id INTEGER PRIMARY KEY AUTOINCREMENT, experiment_id INTEGER NOT NULL, observed_at TEXT NOT NULL, note TEXT, measurement_name TEXT, measurement_value REAL, measurement_unit TEXT, FOREIGN KEY (experiment_id) REFERENCES experiments(id) ON DELETE CASCADE)''',
  );
  await db.execute(
    'CREATE INDEX idx_experiments_updated ON experiments(updated_at)',
  );
  await db.execute(
    'CREATE INDEX idx_observations_experiment ON observations(experiment_id)',
  );
  if (version >= 3) {
    await db.execute(
      '''CREATE TABLE measurements (id INTEGER PRIMARY KEY AUTOINCREMENT, observation_id INTEGER NOT NULL, name TEXT NOT NULL, value REAL NOT NULL, unit TEXT, FOREIGN KEY (observation_id) REFERENCES observations(id) ON DELETE CASCADE)''',
    );
    await db.execute(
      'CREATE INDEX idx_measurements_observation ON measurements(observation_id)',
    );
  }

  final now = DateTime.utc(2026, 12, 1).toIso8601String();
  final experimentId = await db.insert('experiments', {
    'title': 'Legacy experiment',
    'subject': 'Materials',
    'objective': 'Preserve records',
    'status': 'ongoing',
    'created_at': now,
    'updated_at': now,
    if (version >= 2) 'tags': 'legacy',
  });
  final observationId = await db.insert('observations', {
    'experiment_id': experimentId,
    'observed_at': now,
    'measurement_name': 'Load',
    'measurement_value': 12.5,
    'measurement_unit': 'N',
  });
  if (version >= 3) {
    await db.insert('measurements', {
      'observation_id': observationId,
      'name': 'Load',
      'value': 12.5,
      'unit': 'N',
    });
    await db.insert('measurements', {
      'observation_id': observationId,
      'name': 'Displacement',
      'value': 2.4,
      'unit': 'mm',
    });
  }
}
