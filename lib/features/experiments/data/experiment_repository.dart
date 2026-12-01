import '../../../core/database/app_database.dart';
import '../../../core/utils/observation_photo_storage.dart';
import '../models/experiment.dart';

import 'package:sqflite/sqflite.dart';

class ExperimentRepository {
  ExperimentRepository({this.database, ObservationPhotoStorage? photoStorage})
    : photoStorage = photoStorage ?? ObservationPhotoStorage();

  final Database? database;
  final ObservationPhotoStorage photoStorage;
  Future<Database> get _db async {
    final injected = database;
    if (injected != null) return injected;
    return AppDatabase.instance.database;
  }

  Future<List<Experiment>> all() async => (await (await _db).query(
    'experiments',
    orderBy: 'updated_at DESC',
  )).map(Experiment.fromMap).toList();
  Future<int> save(Experiment e) async {
    final db = await _db;
    final now = DateTime.now().toIso8601String();
    final data = e.toMap()..['updated_at'] = now;
    if (e.id == null) {
      data['created_at'] = now;
      return db.insert('experiments', data);
    }
    await db.update('experiments', data, where: 'id = ?', whereArgs: [e.id]);
    return e.id!;
  }

  Future<void> delete(int id) async {
    final db = await _db;
    final photos = await db.query(
      'observations',
      columns: ['photo_path'],
      where: 'experiment_id = ?',
      whereArgs: [id],
    );
    await db.delete('experiments', where: 'id = ?', whereArgs: [id]);
    await photoStorage.deleteAll(
      photos.map((row) => row['photo_path'] as String?),
    );
  }

  Future<void> clear() async {
    final db = await _db;
    final photos = await db.query('observations', columns: ['photo_path']);
    await db.transaction((txn) async {
      await txn.delete('observations');
      await txn.delete('experiments');
    });
    await photoStorage.deleteAll(
      photos.map((row) => row['photo_path'] as String?),
    );
  }
}
