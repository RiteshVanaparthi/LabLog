import 'package:flutter_test/flutter_test.dart';
import 'package:lablog/features/experiments/models/experiment.dart';
import 'package:lablog/features/observations/models/observation.dart';

void main() {
  test('experiment maps preserve required and optional fields', () {
    const experiment = Experiment(
      id: 4,
      title: 'Tensile test',
      subject: 'Materials',
      objective: 'Measure strength',
      status: 'draft',
      createdAt: '2026-12-01T12:00:00Z',
      updatedAt: '2026-12-01T12:00:00Z',
    );
    final map = experiment.toMap()..['id'] = experiment.id;
    final restored = Experiment.fromMap(map);
    expect(restored.id, 4);
    expect(restored.title, 'Tensile test');
    expect(restored.hypothesis, isNull);
  });

  test('observation supports text-only records and numeric measurements', () {
    const note = Observation(
      id: 1,
      experimentId: 2,
      observedAt: '2026-12-01T12:00:00Z',
      note: 'Surface changed',
    );
    final restored = Observation.fromMap({...note.toMap(), 'id': note.id});
    expect(restored.experimentId, 2);
    expect(restored.note, 'Surface changed');
    expect(restored.measurementValue, isNull);
    const measured = Observation(
      experimentId: 2,
      observedAt: '2026-12-01T12:00:00Z',
      measurementName: 'Mass',
      measurementValue: 12.5,
      measurementUnit: 'g',
    );
    expect(
      Observation.fromMap({...measured.toMap(), 'id': 2}).measurementValue,
      12.5,
    );
  });
}
