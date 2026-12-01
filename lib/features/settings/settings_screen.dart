import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';

import '../../features/experiments/viewmodels/experiment_view_model.dart';
import '../../core/theme/theme_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.vm});
  final ExperimentViewModel vm;
  Future<void> _export(BuildContext context) async {
    try {
      final rows = await vm.observations.exportRows();
      const headers = [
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
      final csv = const ListToCsvConverter().convert([
        headers,
        ...rows.map((r) => headers.map((h) => r[h]).toList()),
      ]);
      final dir = await getApplicationDocumentsDirectory();
      final file = File(
        '${dir.path}/lablog_export_${DateTime.now().millisecondsSinceEpoch}.csv',
      );
      await file.writeAsString(csv);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'LabLog experiment and observation export',
        ),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Export failed. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings & export')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.ios_share),
            title: const Text('Export notebook as CSV'),
            subtitle: const Text('Includes experiments and dated observations'),
            onTap: () => _export(context),
          ),
        ),
        Consumer<ThemeController>(
          builder: (context, theme, _) => SwitchListTile(
            title: const Text('Dark theme'),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: theme.mode == ThemeMode.dark,
            onChanged: theme.setDark,
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.menu_book_outlined),
            title: Text('LabLog'),
            subtitle: Text(
              'Offline-first engineering notebook · Version 1.1.11',
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('DATA', style: Theme.of(context).textTheme.labelMedium),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.delete_forever_outlined,
              color: Colors.red,
            ),
            title: const Text(
              'Clear all data',
              style: TextStyle(color: Colors.red),
            ),
            subtitle: const Text(
              'Permanently remove every experiment and observation',
            ),
            onTap: () async {
              final text = TextEditingController();
              final yes = await showDialog<bool>(
                context: context,
                builder: (d) => AlertDialog(
                  title: const Text('Clear your notebook?'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'This cannot be undone. Type CLEAR to confirm.',
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: text,
                        decoration: const InputDecoration(
                          labelText: 'Type CLEAR',
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(d, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(d, text.text == 'CLEAR'),
                      child: const Text('Clear all'),
                    ),
                  ],
                ),
              );
              if (yes == true) {
                await vm.clear();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notebook cleared.')),
                  );
                }
              }
            },
          ),
        ),
      ],
    ),
  );
}
