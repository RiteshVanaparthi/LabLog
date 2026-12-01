import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:lablog/core/database/app_database.dart';
import 'package:lablog/core/utils/observation_photo_storage.dart';
import 'package:lablog/features/experiments/data/experiment_repository.dart';
import 'package:lablog/features/experiments/models/experiment.dart';
import 'package:lablog/features/observations/data/observation_repository.dart';
import 'package:lablog/features/observations/models/observation.dart';

void main() {
  late Database database;
  late ExperimentRepository experiments;
  late ObservationRepository observations;
  late Directory documents;
  late ObservationPhotoStorage photoStorage;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    documents = await Directory.systemTemp.createTemp(
      'lablog-repository-test-',
    );
    photoStorage = ObservationPhotoStorage(
      documentsDirectory: () async => documents,
    );
    database = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) => AppDatabase.createSchema(db),
      ),
    );
    experiments = ExperimentRepository(
      database: database,
      photoStorage: photoStorage,
    );
    observations = ObservationRepository(
      database: database,
      photoStorage: photoStorage,
    );
  });

  tearDown(() async {
    await database.close();
    await documents.delete(recursive: true);
  });

  Future<String> createPhoto(String name) async {
    final source = File(p.join(documents.path, name));
    await source.writeAsBytes([1, 2, 3]);
    return photoStorage.copy(source.path);
  }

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

  test('multiple measurements are saved, edited, and retrieved', () async {
    final experimentId = await experiments.save(
      const Experiment(
        title: 'Thermal test',
        subject: 'Materials',
        objective: 'Track temperature and pressure',
      ),
    );
    final observedAt = DateTime.utc(2026, 12, 1).toIso8601String();
    await observations.save(
      Observation(
        experimentId: experimentId,
        observedAt: observedAt,
        measurements: const [
          Measurement(name: 'Temperature', value: 21.5, unit: 'C'),
          Measurement(name: 'Pressure', value: 101.2, unit: 'kPa'),
        ],
      ),
    );

    final created = (await observations.forExperiment(experimentId)).single;
    expect(created.measurements.map((measurement) => measurement.name), [
      'Temperature',
      'Pressure',
    ]);
    await observations.save(
      Observation(
        id: created.id,
        experimentId: experimentId,
        observedAt: observedAt,
        measurements: const [
          Measurement(name: 'Temperature', value: 22.0, unit: 'C'),
          Measurement(name: 'Humidity', value: 40, unit: '%'),
        ],
      ),
    );

    final edited = (await observations.forExperiment(experimentId)).single;
    expect(
      edited.measurements.map(
        (measurement) =>
            (measurement.name, measurement.value, measurement.unit),
      ),
      [('Temperature', 22.0, 'C'), ('Humidity', 40.0, '%')],
    );
  });

  test('observation deletion removes its photo', () async {
    final experimentId = await experiments.save(
      const Experiment(
        title: 'Photo test',
        subject: 'Optics',
        objective: 'Record setup',
      ),
    );
    final photoPath = await createPhoto('observation.jpg');
    await observations.save(
      Observation(
        experimentId: experimentId,
        observedAt: DateTime.utc(2026, 12, 1).toIso8601String(),
        photoPath: photoPath,
      ),
    );
    final observationId = (await observations.forExperiment(experimentId))
        .single
        .id!;

    await observations.delete(observationId);

    expect(await File(photoPath).exists(), isFalse);
    expect(await observations.forExperiment(experimentId), isEmpty);
  });

  test('experiment deletion removes observation photos', () async {
    final experimentId = await experiments.save(
      const Experiment(
        title: 'Photo test',
        subject: 'Optics',
        objective: 'Record setup',
      ),
    );
    final photoPath = await createPhoto('experiment-observation.jpg');
    await observations.save(
      Observation(
        experimentId: experimentId,
        observedAt: DateTime.utc(2026, 12, 1).toIso8601String(),
        photoPath: photoPath,
      ),
    );

    await experiments.delete(experimentId);

    expect(await File(photoPath).exists(), isFalse);
    expect(await observations.forExperiment(experimentId), isEmpty);
  });

  test('clear removes all observation photos', () async {
    final photoPaths = <String>[];
    for (var i = 0; i < 2; i++) {
      final experimentId = await experiments.save(
        Experiment(
          title: 'Photo test $i',
          subject: 'Optics',
          objective: 'Record setup',
        ),
      );
      final photoPath = await createPhoto('clear-$i.jpg');
      photoPaths.add(photoPath);
      await observations.save(
        Observation(
          experimentId: experimentId,
          observedAt: DateTime.utc(2026, 12, 1).toIso8601String(),
          photoPath: photoPath,
        ),
      );
    }

    await experiments.clear();

    for (final photoPath in photoPaths) {
      expect(await File(photoPath).exists(), isFalse);
    }
    expect(await experiments.all(), isEmpty);
  });
}
