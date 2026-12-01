import 'package:csv/csv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:lablog/core/database/app_database.dart';
import 'package:lablog/features/experiments/data/experiment_repository.dart';
import 'package:lablog/features/experiments/models/experiment.dart';
import 'package:lablog/features/observations/data/observation_csv_export.dart';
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
        version: 4,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) => AppDatabase.createSchema(db),
      ),
    );
    experiments = ExperimentRepository(database: database);
    observations = ObservationRepository(database: database);
  });

  tearDown(() => database.close());

  test(
    'CSV escapes special characters and includes empty-observation rows',
    () async {
      const specialTitle = 'Beam, "under load"\nsecond line';
      final experimentId = await experiments.save(
        const Experiment(
          title: specialTitle,
          subject: 'Materials',
          objective: 'Check CSV quoting',
        ),
      );
      await observations.save(
        Observation(
          experimentId: experimentId,
          observedAt: DateTime.utc(2026, 12, 1).toIso8601String(),
          note: 'line one, "quoted"\nline two',
        ),
      );
      await experiments.save(
        const Experiment(
          title: 'No observations',
          subject: 'Materials',
          objective: 'Check blank export columns',
        ),
      );

      final csv = observationsToCsv(await observations.exportRows());
      final rows = const CsvToListConverter().convert(csv);

      expect(rows.first, observationCsvHeaders);
      final escapedRow = rows.singleWhere((row) => row[1] == specialTitle);
      expect(escapedRow[12], 'line one, "quoted"\nline two');
      final emptyObservationRow = rows.singleWhere(
        (row) => row[1] == 'No observations',
      );
      expect(emptyObservationRow[10], '');
      expect(emptyObservationRow[11], '');
      expect(emptyObservationRow[12], '');
    },
  );
}
