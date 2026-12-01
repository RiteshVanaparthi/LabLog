class Observation {
  const Observation({
    this.id,
    required this.experimentId,
    required this.observedAt,
    this.note,
    this.measurementName,
    this.measurementValue,
    this.measurementUnit,
    this.photoPath,
    this.measurements = const [],
  });
  final int? id, experimentId;
  final String observedAt;
  final String? note, measurementName, measurementUnit;
  final String? photoPath;
  final double? measurementValue;
  final List<Measurement> measurements;
  Map<String, Object?> toMap() => {
    'experiment_id': experimentId,
    'observed_at': observedAt,
    'note': note,
    'measurement_name': measurementName,
    'measurement_value': measurementValue,
    'measurement_unit': measurementUnit,
    'photo_path': photoPath,
  };
  factory Observation.fromMap(Map<String, Object?> m) => Observation(
    id: m['id'] as int,
    experimentId: m['experiment_id'] as int,
    observedAt: m['observed_at'] as String,
    note: m['note'] as String?,
    measurementName: m['measurement_name'] as String?,
    measurementValue: (m['measurement_value'] as num?)?.toDouble(),
    measurementUnit: m['measurement_unit'] as String?,
    photoPath: m['photo_path'] as String?,
    measurements: const [],
  );
}

class Measurement {
  const Measurement({
    this.id,
    required this.name,
    required this.value,
    this.unit,
  });
  final int? id;
  final String name;
  final double value;
  final String? unit;
  Map<String, Object?> toMap(int observationId) => {
    'observation_id': observationId,
    'name': name,
    'value': value,
    'unit': unit,
  };
  factory Measurement.fromMap(Map<String, Object?> map) => Measurement(
    id: map['id'] as int?,
    name: map['name'] as String,
    value: (map['value'] as num).toDouble(),
    unit: map['unit'] as String?,
  );
}
