import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../experiments/viewmodels/experiment_view_model.dart';
import '../models/observation.dart';

class ObservationFormScreen extends StatefulWidget {
  const ObservationFormScreen({super.key, required this.experimentId});
  final int experimentId;
  @override
  State<ObservationFormScreen> createState() => _ObservationFormScreenState();
}

class _ObservationFormScreenState extends State<ObservationFormScreen> {
  final form = GlobalKey<FormState>();
  final note = TextEditingController();
  final measurements = <_MeasurementInput>[];
  DateTime date = DateTime.now();
  String? photoPath;
  @override
  void dispose() {
    note.dispose();
    for (final row in measurements) {
      row.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add observation')),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ListTile(
            title: const Text('Observed at'),
            subtitle: Text(date.toLocal().toString()),
            trailing: const Icon(Icons.calendar_month),
            onTap: _chooseDate,
          ),
          TextFormField(
            controller: note,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Observation note'),
          ),
          OutlinedButton.icon(
            onPressed: _pickPhoto,
            icon: const Icon(Icons.add_a_photo_outlined),
            label: Text(
              photoPath == null ? 'Add setup photo' : 'Change setup photo',
            ),
          ),
          if (photoPath != null)
            Image.file(File(photoPath!), height: 180, fit: BoxFit.cover),
          const SizedBox(height: 12),
          for (var i = 0; i < measurements.length; i++) _measurementRow(i),
          TextButton.icon(
            onPressed: () =>
                setState(() => measurements.add(_MeasurementInput())),
            icon: const Icon(Icons.add),
            label: const Text('Add measurement'),
          ),
          const SizedBox(height: 18),
          FilledButton(onPressed: _save, child: const Text('Save observation')),
        ],
      ),
    ),
  );

  Widget _measurementRow(int i) {
    final row = measurements[i];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: row.name,
                    decoration: const InputDecoration(
                      labelText: 'Measurement name',
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      setState(() => measurements.removeAt(i).dispose()),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: row.value,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Value'),
                    validator: (s) =>
                        row.name.text.trim().isNotEmpty &&
                            (s == null || double.tryParse(s.trim()) == null)
                        ? 'Enter a number.'
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: row.unit,
                    decoration: const InputDecoration(labelText: 'Unit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _chooseDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (!mounted || d == null) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(date),
    );
    if (!mounted) return;
    setState(
      () => date = DateTime(
        d.year,
        d.month,
        d.day,
        t?.hour ?? date.hour,
        t?.minute ?? date.minute,
      ),
    );
  }

  Future<void> _pickPhoto() async {
    final photo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (!mounted || photo == null) return;
    setState(() => photoPath = photo.path);
  }

  Future<void> _save() async {
    if (!form.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    await context.read<ExperimentViewModel>().addObservation(
      Observation(
        experimentId: widget.experimentId,
        observedAt: date.toIso8601String(),
        note: note.text.trim().emptyToNull,
        photoPath: photoPath,
        measurements: measurements
            .where(
              (m) =>
                  m.name.text.trim().isNotEmpty &&
                  m.value.text.trim().isNotEmpty,
            )
            .map(
              (m) => Measurement(
                name: m.name.text.trim(),
                value: double.parse(m.value.text.trim()),
                unit: m.unit.text.trim().emptyToNull,
              ),
            )
            .toList(),
      ),
    );
    if (mounted) navigator.pop();
  }
}

class _MeasurementInput {
  final name = TextEditingController();
  final value = TextEditingController();
  final unit = TextEditingController();
  void dispose() {
    name.dispose();
    value.dispose();
    unit.dispose();
  }
}

extension on String {
  String? get emptyToNull => isEmpty ? null : this;
}
