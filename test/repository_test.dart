import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:lablog/core/database/app_database.dart';
import 'package:lablog/features/experiments/data/experiment_repository.dart';
import 'package:lablog/features/experiments/models/experiment.dart';
import 'package:lablog/features/observations/data/observation_repository.dart';
import 'package:lablog/features/observations/models/observation.dart';

void main() {
  late Database database;
  late ExperimentRepository experiments;
  late ObservationRepository observations;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    database = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) => AppDatabase.createSchema(db),
      ),
    );
    experiments = ExperimentRepository(database: database);
    observations = ObservationRepository(database: database);
  });

  tearDown(() => database.close());

  test('repositories create, update, list, and cascade delete', () async {
    final id = await experiments.save(
      const Experiment(
        title: 'Beam test',
        subject: 'Structures',
        objective: 'Measure deflection',
      ),
    );
    final created = (await experiments.all()).single;
    expect(created.id, id);
    expect(created.status, 'ongoing');

    await observations.save(
      Observation(
        experimentId: id,
        observedAt: DateTime.utc(2026, 12, 1).toIso8601String(),
        note: 'Initial reading',
        measurementName: 'Deflection',
        measurementValue: 1.25,
        measurementUnit: 'mm',
      ),
    );
    expect(
      (await observations.forExperiment(id)).single.note,
      'Initial reading',
    );

    await experiments.save(
      Experiment(
        id: id,
        title: 'Beam test revised',
        subject: 'Structures',
        objective: 'Measure deflection',
        createdAt: created.createdAt,
        status: 'completed',
      ),
    );
    final updated = (await experiments.all()).single;
    expect(updated.title, 'Beam test revised');
    expect(updated.createdAt, created.createdAt);
    expect(updated.status, 'completed');
    expect((await observations.exportRows()).single['measurement_value'], 1.25);

    await experiments.delete(id);
    expect(await experiments.all(), isEmpty);
    expect(await observations.forExperiment(id), isEmpty);
  });
}
