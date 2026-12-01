import 'package:flutter/foundation.dart';

import '../../observations/data/observation_repository.dart';
import '../../observations/models/observation.dart';
import '../data/experiment_repository.dart';
import '../models/experiment.dart';

class ExperimentViewModel extends ChangeNotifier {
  ExperimentViewModel(this.repository, this.observations);
  final ExperimentRepository repository;
  final ObservationRepository observations;
  List<Experiment> items = [];
  bool loading = true;
  String error = '';
  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      items = await repository.all();
      error = '';
    } catch (_) {
      error = 'Could not load your notebook.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> save(Experiment e) async {
    await repository.save(e);
    await load();
  }

  Future<void> delete(Experiment e) async {
    await repository.delete(e.id!);
    await load();
  }

  Future<void> addObservation(Observation o) async {
    await observations.save(o);
  }

  Future<List<Observation>> getObservations(int id) =>
      observations.forExperiment(id);
  Future<void> clear() async {
    await repository.clear();
    await load();
  }

  int get ongoingCount => items.where((e) => e.status == 'ongoing').length;
  int get completedCount => items.where((e) => e.status == 'completed').length;
}
