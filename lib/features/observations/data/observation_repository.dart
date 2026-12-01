import '../../../core/database/app_database.dart';
import '../../../core/utils/observation_photo_storage.dart';
import '../models/observation.dart';

import 'package:sqflite/sqflite.dart';

class ObservationRepository {
  ObservationRepository({this.database, ObservationPhotoStorage? photoStorage})
    : photoStorage = photoStorage ?? ObservationPhotoStorage();

  final Database? database;
  final ObservationPhotoStorage photoStorage;
  Future<Database> get _db async {
    final injected = database;
    if (injected != null) return injected;
    return AppDatabase.instance.database;
  }

  Future<List<Observation>> forExperiment(int id) async => _withMeasurements(
    await (await _db).query(
      'observations',
      where: 'experiment_id = ?',
      whereArgs: [id],
      orderBy: 'observed_at DESC',
    ),
  );

  Future<List<Observation>> _withMeasurements(
    List<Map<String, Object?>> rows,
  ) async {
    final db = await _db;
    final result = <Observation>[];
    for (final row in rows) {
      final observation = Observation.fromMap(row);
      final values = await db.query(
        'measurements',
        where: 'observation_id = ?',
        whereArgs: [observation.id],
      );
      result.add(
        Observation(
          id: observation.id,
          experimentId: observation.experimentId,
          observedAt: observation.observedAt,
          note: observation.note,
          measurementName: observation.measurementName,
          measurementValue: observation.measurementValue,
          measurementUnit: observation.measurementUnit,
          photoPath: observation.photoPath,
          measurements: values.map(Measurement.fromMap).toList(),
        ),
      );
    }
    return result;
  }

  Future<void> save(Observation o) async =>
      (await _db).transaction((txn) async {
        final id = o.id == null
            ? await txn.insert('observations', o.toMap())
            : o.id!;
        if (o.id != null) {
          await txn.update(
            'observations',
            o.toMap(),
            where: 'id = ?',
            whereArgs: [id],
          );
          await txn.delete(
            'measurements',
            where: 'observation_id = ?',
            whereArgs: [id],
          );
        }
        for (final measurement in o.measurements) {
          await txn.insert('measurements', measurement.toMap(id));
        }
      });
  Future<void> delete(int id) async {
    final db = await _db;
    final rows = await db.query(
      'observations',
      columns: ['photo_path'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    await db.delete('observations', where: 'id = ?', whereArgs: [id]);
    if (rows.isNotEmpty) {
      await photoStorage.delete(rows.first['photo_path'] as String?);
    }
  }

  Future<List<Map<String, Object?>>> exportRows() async {
    final db = await _db;
    return db.rawQuery(
      """SELECT e.id AS experiment_id, e.title, e.subject, e.objective, e.hypothesis, e.procedure, e.conclusion, e.status, e.created_at, e.updated_at, o.id AS observation_id, o.observed_at, o.note, o.measurement_name, o.measurement_value, o.measurement_unit, (SELECT group_concat(name || ': ' || value || ' ' || COALESCE(unit, ''), '; ') FROM measurements m WHERE m.observation_id = o.id) AS measurements FROM experiments e LEFT JOIN observations o ON e.id = o.experiment_id ORDER BY e.updated_at DESC, o.observed_at""",
    );
  }
}
