import 'package:flutter/material.dart';

import '../../../shared/widgets/experiment_tile.dart';
import '../viewmodels/experiment_view_model.dart';

class ExperimentListScreen extends StatefulWidget {
  const ExperimentListScreen({super.key, required this.vm});

  final ExperimentViewModel vm;

  @override
  State<ExperimentListScreen> createState() => _ExperimentListScreenState();
}

class _ExperimentListScreenState extends State<ExperimentListScreen> {
  String query = '';
  String status = 'all';
  String tag = 'all';
  String sort = 'recent';

  @override
  Widget build(BuildContext context) {
    final tags =
        widget.vm.items.expand((experiment) => experiment.tags).toSet().toList()
          ..sort();
    var items = widget.vm.items.where((experiment) {
      final normalizedQuery = query.toLowerCase();
      final matchesQuery =
          experiment.title.toLowerCase().contains(normalizedQuery) ||
          experiment.subject.toLowerCase().contains(normalizedQuery) ||
          experiment.tags.any(
            (value) => value.toLowerCase().contains(normalizedQuery),
          );
      final matchesTag = tag == 'all' || experiment.tags.contains(tag);
      return matchesQuery &&
          matchesTag &&
          (status == 'all' || experiment.status == status);
    }).toList();
    if (sort == 'title') {
      items.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    } else if (sort == 'oldest') {
      items.sort((a, b) => a.updatedAt!.compareTo(b.updatedAt!));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Experiments')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search title or subject',
              ),
              onChanged: (value) => setState(() => query = value),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: ['all', 'draft', 'ongoing', 'completed']
                  .map(
                    (value) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(_capitalize(value)),
                        selected: status == value,
                        onSelected: (_) => setState(() => status = value),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          if (tags.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: ['all', ...tags]
                    .map(
                      (value) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(value == 'all' ? 'All tags' : value),
                          selected: tag == value,
                          onSelected: (_) => setState(() => tag = value),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: DropdownButtonFormField<String>(
              initialValue: sort,
              decoration: const InputDecoration(labelText: 'Sort by'),
              items: const [
                DropdownMenuItem(
                  value: 'recent',
                  child: Text('Recently updated'),
                ),
                DropdownMenuItem(value: 'oldest', child: Text('Oldest')),
                DropdownMenuItem(value: 'title', child: Text('Title A–Z')),
              ],
              onChanged: (value) => setState(() => sort = value!),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: Text(
                        'No experiments match this view. Try another search or create a new record.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: items
                        .map(
                          (experiment) => ExperimentTile(
                            experiment: experiment,
                            onChanged: widget.vm.load,
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }

  String _capitalize(String value) =>
      '${value[0].toUpperCase()}${value.substring(1)}';
}
