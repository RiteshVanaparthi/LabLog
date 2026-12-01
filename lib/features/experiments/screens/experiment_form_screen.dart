import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/experiment.dart';
import '../viewmodels/experiment_view_model.dart';

class ExperimentFormScreen extends StatefulWidget {
  const ExperimentFormScreen({super.key, this.experiment});

  final Experiment? experiment;

  @override
  State<ExperimentFormScreen> createState() => _ExperimentFormScreenState();
}

class _ExperimentFormScreenState extends State<ExperimentFormScreen> {
  final form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> controllers;
  late String status;
  bool saving = false;

  static const fields = [
    'title',
    'subject',
    'objective',
    'hypothesis',
    'procedure',
    'conclusion',
    'tags',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.experiment;
    final values = <String, String?>{
      'title': e?.title,
      'subject': e?.subject,
      'objective': e?.objective,
      'hypothesis': e?.hypothesis,
      'procedure': e?.procedure,
      'conclusion': e?.conclusion,
      'tags': e?.tags.join(', '),
    };
    controllers = {
      for (final field in fields)
        field: TextEditingController(text: values[field]),
    };
    status = e?.status ?? 'ongoing';
  }

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.experiment == null ? 'New experiment' : 'Edit experiment',
      ),
      actions: [
        if (widget.experiment == null)
          PopupMenuButton<String>(
            tooltip: 'Use template',
            icon: const Icon(Icons.copy_all_outlined),
            onSelected: (template) {
              final values = template == 'materials'
                  ? [
                      'Material strength test',
                      'Materials science',
                      'Compare mechanical properties under controlled loading.',
                    ]
                  : [
                      'Environmental observation',
                      'Environmental science',
                      'Record how environmental conditions affect the study system.',
                    ];
              controllers['title']!.text = values[0];
              controllers['subject']!.text = values[1];
              controllers['objective']!.text = values[2];
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'materials', child: Text('Materials test')),
              PopupMenuItem(
                value: 'environment',
                child: Text('Environmental study'),
              ),
            ],
          ),
      ],
    ),
    body: Form(
      key: form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final field in fields)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: TextFormField(
                  controller: controllers[field],
                  maxLines: ['title', 'subject', 'tags'].contains(field)
                      ? 1
                      : 3,
                  decoration: InputDecoration(
                    labelText:
                        '${_label(field)}'
                        '${_required(field) ? ' *' : ''}',
                  ),
                  validator: _required(field)
                      ? (value) => value == null || value.trim().isEmpty
                            ? 'Please enter ${field == 'objective' ? 'an' : 'a'} ${_label(field).toLowerCase()}.'
                            : null
                      : null,
                ),
              ),
            DropdownButtonFormField<String>(
              initialValue: status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: const [
                DropdownMenuItem(value: 'draft', child: Text('Draft')),
                DropdownMenuItem(value: 'ongoing', child: Text('Ongoing')),
                DropdownMenuItem(value: 'completed', child: Text('Completed')),
              ],
              onChanged: (value) => setState(() => status = value!),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: saving ? null : _save,
              child: Text(saving ? 'Saving…' : 'Save experiment'),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _save() async {
    if (!form.currentState!.validate()) return;
    setState(() => saving = true);
    String? optional(String key) {
      final value = controllers[key]!.text.trim();
      return value.isEmpty ? null : value;
    }

    final experiment = Experiment(
      id: widget.experiment?.id,
      title: controllers['title']!.text.trim(),
      subject: controllers['subject']!.text.trim(),
      objective: controllers['objective']!.text.trim(),
      hypothesis: optional('hypothesis'),
      procedure: optional('procedure'),
      conclusion: optional('conclusion'),
      status: status,
      tags: controllers['tags']!.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toSet()
          .toList(),
      createdAt: widget.experiment?.createdAt,
    );
    try {
      await context.read<ExperimentViewModel>().save(experiment);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save this experiment.')),
        );
      }
    }
  }

  String _label(String field) =>
      '${field[0].toUpperCase()}${field.substring(1)}';

  bool _required(String field) =>
      ['title', 'subject', 'objective'].contains(field);
}
