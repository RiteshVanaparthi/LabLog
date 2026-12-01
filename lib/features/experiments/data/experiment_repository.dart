import '../../../core/database/app_database.dart';
import '../models/experiment.dart';

import 'package:sqflite/sqflite.dart';

class ExperimentRepository {
  ExperimentRepository({this.database});

  final Database? database;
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

  Future<void> delete(int id) async =>
      (await _db).delete('experiments', where: 'id = ?', whereArgs: [id]);
  Future<void> clear() async => (await _db).transaction((txn) async {
    await txn.delete('observations');
    await txn.delete('experiments');
  });
}
