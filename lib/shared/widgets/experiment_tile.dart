import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../features/experiments/models/experiment.dart';
import '../../features/experiments/screens/experiment_detail_screen.dart';

class ExperimentTile extends StatelessWidget {
  const ExperimentTile({
    super.key,
    required this.experiment,
    required this.onChanged,
  });
  final Experiment experiment;
  final Future<void> Function() onChanged;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      title: Text(
        experiment.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          '${experiment.subject}  ·  ${DateFormat.yMMMd().format(DateTime.parse(experiment.updatedAt!))}',
        ),
      ),
      trailing: _Status(status: experiment.status),
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ExperimentDetailScreen(
              experiment: experiment,
              onChanged: onChanged,
            ),
          ),
        );
      },
    ),
  );
}

class _Status extends StatelessWidget {
  const _Status({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    final color = status == 'completed'
        ? Colors.teal
        : status == 'draft'
        ? Colors.blueGrey
        : Colors.orange.shade800;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status[0].toUpperCase() + status.substring(1),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
