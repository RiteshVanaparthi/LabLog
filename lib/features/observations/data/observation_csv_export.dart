import 'package:csv/csv.dart';

const observationCsvHeaders = [
  'experiment_id',
  'title',
  'subject',
  'objective',
  'hypothesis',
  'procedure',
  'conclusion',
  'status',
  'created_at',
  'updated_at',
  'observation_id',
  'observed_at',
  'note',
  'measurement_name',
  'measurement_value',
  'measurement_unit',
  'measurements',
];

String observationsToCsv(List<Map<String, Object?>> rows) =>
    const ListToCsvConverter().convert([
      observationCsvHeaders,
      ...rows.map(
        (row) =>
            observationCsvHeaders.map((header) => row[header] ?? '').toList(),
      ),
    ]);
