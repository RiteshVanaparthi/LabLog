import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';

import '../../features/experiments/viewmodels/experiment_view_model.dart';
import '../../features/observations/data/observation_csv_export.dart';
import '../../core/theme/theme_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.vm});
  final ExperimentViewModel vm;
  Future<void> _export(BuildContext context) async {
    try {
      final rows = await vm.observations.exportRows();
      final csv = observationsToCsv(rows);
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
          builder: (context, theme, _) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.brightness_6_outlined),
                    title: Text('Appearance'),
                  ),
                  Center(
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_outlined),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.settings_suggest_outlined),
                          label: Text('System'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_outlined),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {theme.mode},
                      onSelectionChanged: (selection) =>
                          theme.setMode(selection.first),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.menu_book_outlined),
            title: Text('LabLog'),
            subtitle: Text(
              'Offline-first engineering notebook · Version 2.5.0',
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
