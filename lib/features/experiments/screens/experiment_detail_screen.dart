import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../observations/models/observation.dart';
import '../../observations/screens/observation_form_screen.dart';
import '../models/experiment.dart';
import '../viewmodels/experiment_view_model.dart';
import 'experiment_form_screen.dart';

class ExperimentDetailScreen extends StatefulWidget {
  const ExperimentDetailScreen({
    super.key,
    required this.experiment,
    required this.onChanged,
  });

  final Experiment experiment;
  final Future<void> Function() onChanged;

  @override
  State<ExperimentDetailScreen> createState() => _ExperimentDetailScreenState();
}

class _ExperimentDetailScreenState extends State<ExperimentDetailScreen> {
  late Future<List<Observation>> future;

  @override
  void initState() {
    super.initState();
    future = context.read<ExperimentViewModel>().getObservations(
      widget.experiment.id!,
    );
  }

  void reload() {
    setState(() {
      future = context.read<ExperimentViewModel>().getObservations(
        widget.experiment.id!,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final experiment = widget.experiment;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Experiment'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              await Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => ExperimentFormScreen(experiment: experiment),
                ),
              );
              if (!context.mounted) return;
              await widget.onChanged();
              if (!context.mounted) return;
              Navigator.pop(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Delete experiment?'),
                  content: const Text(
                    'This also permanently deletes its observations.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirmed == true && context.mounted) {
                await context.read<ExperimentViewModel>().delete(experiment);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push<void>(
            context,
            MaterialPageRoute<void>(
              builder: (_) =>
                  ObservationFormScreen(experimentId: experiment.id!),
            ),
          );
          reload();
        },
        icon: const Icon(Icons.add),
        label: const Text('Observation'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        children: [
          Text(
            experiment.subject.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            experiment.title,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Chip(
            label: Text(
              experiment.status[0].toUpperCase() +
                  experiment.status.substring(1),
            ),
          ),
          if (experiment.tags.isNotEmpty)
            Wrap(
              spacing: 6,
              children: experiment.tags
                  .map((tag) => Chip(label: Text(tag)))
                  .toList(),
            ),
          _section(context, 'Objective', experiment.objective),
          if (experiment.hypothesis?.isNotEmpty == true)
            _section(context, 'Hypothesis', experiment.hypothesis!),
          if (experiment.procedure?.isNotEmpty == true)
            _section(context, 'Procedure', experiment.procedure!),
          if (experiment.conclusion?.isNotEmpty == true)
            _section(context, 'Conclusion', experiment.conclusion!),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Created ${DateFormat.yMMMd().add_jm().format(DateTime.parse(experiment.createdAt!))}\n'
                'Updated ${DateFormat.yMMMd().add_jm().format(DateTime.parse(experiment.updatedAt!))}',
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Observation timeline',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<Observation>>(
            future: future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Text('Could not load observations.');
              }
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return const Text(
                  'No observations yet. Add a dated note or measurement.',
                );
              }
              return Column(
                children: [
                  MeasurementHistoryChart(items: items),
                  ...items.map((observation) {
                    final details = <String>[
                      if (observation.note?.isNotEmpty == true)
                        observation.note!,
                      ...observation.measurements.map(
                        (m) => '${m.name}: ${m.value} ${m.unit ?? ''}',
                      ),
                      if (observation.measurements.isEmpty &&
                          observation.measurementName?.isNotEmpty == true)
                        '${observation.measurementName}: '
                            '${observation.measurementValue} '
                            '${observation.measurementUnit ?? ''}',
                    ];
                    return Card(
                      child: Column(
                        children: [
                          if (observation.photoPath != null)
                            Image.file(
                              File(observation.photoPath!),
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ListTile(
                            leading: const Icon(Icons.circle, size: 12),
                            title: Text(
                              DateFormat.yMMMd().add_jm().format(
                                DateTime.parse(observation.observedAt),
                              ),
                            ),
                            subtitle: Text(details.join('\n')),
                            trailing: Wrap(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () async {
                                    await Navigator.push<void>(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (_) => ObservationFormScreen(
                                          experimentId: experiment.id!,
                                          observation: observation,
                                        ),
                                      ),
                                    );
                                    if (context.mounted) reload();
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () async {
                                    final confirmed = await showDialog<bool>(
                                      context: context,
                                      builder: (dialogContext) => AlertDialog(
                                        title: const Text(
                                          'Delete observation?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(
                                              dialogContext,
                                              false,
                                            ),
                                            child: const Text('Cancel'),
                                          ),
                                          FilledButton(
                                            onPressed: () => Navigator.pop(
                                              dialogContext,
                                              true,
                                            ),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirmed == true &&
                                        observation.id != null &&
                                        context.mounted) {
                                      await context
                                          .read<ExperimentViewModel>()
                                          .observations
                                          .delete(observation.id!);
                                      reload();
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, String body) => Card(
    margin: const EdgeInsets.only(top: 10),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(body),
        ],
      ),
    ),
  );
}

class MeasurementHistoryChart extends StatefulWidget {
  const MeasurementHistoryChart({super.key, required this.items});
  final List<Observation> items;

  @override
  State<MeasurementHistoryChart> createState() =>
      _MeasurementHistoryChartState();
}

class _MeasurementHistoryChartState extends State<MeasurementHistoryChart> {
  String? selectedName;

  @override
  Widget build(BuildContext context) {
    final series = <String, List<(DateTime, Measurement)>>{};
    for (final observation in widget.items) {
      for (final measurement in observation.measurements) {
        series.putIfAbsent(measurement.name, () => []).add((
          DateTime.parse(observation.observedAt),
          measurement,
        ));
      }
    }
    final eligibleSeries = Map.fromEntries(
      series.entries.where((entry) => entry.value.length >= 2),
    );
    if (eligibleSeries.isEmpty) return const SizedBox.shrink();
    final name = eligibleSeries.containsKey(selectedName)
        ? selectedName!
        : eligibleSeries.keys.first;
    final points = eligibleSeries[name]!..sort((a, b) => a.$1.compareTo(b.$1));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    '$name history',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                if (eligibleSeries.length > 1)
                  SizedBox(
                    width: 140,
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: name,
                      items: eligibleSeries.keys
                          .map(
                            (key) => DropdownMenuItem(
                              value: key,
                              child: Text(
                                key,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => selectedName = value);
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 130,
              width: double.infinity,
              child: CustomPaint(
                painter: _HistoryPainter(
                  points.map((point) => point.$2.value).toList(),
                  Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryPainter extends CustomPainter {
  const _HistoryPainter(this.values, this.color);
  final List<double> values;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    final spread = high - low == 0 ? 1.0 : high - low;
    final line = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final dots = Paint()..color = color;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final point = Offset(
        i * size.width / (values.length - 1),
        size.height - ((values[i] - low) / spread * (size.height - 12)) - 6,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawCircle(point, 4, dots);
    }
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(covariant _HistoryPainter oldDelegate) =>
      values != oldDelegate.values || color != oldDelegate.color;
}
