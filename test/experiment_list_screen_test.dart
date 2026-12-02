import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lablog/features/experiments/data/experiment_repository.dart';
import 'package:lablog/features/experiments/models/experiment.dart';
import 'package:lablog/features/experiments/screens/experiment_list_screen.dart';
import 'package:lablog/features/experiments/viewmodels/experiment_view_model.dart';
import 'package:lablog/features/observations/data/observation_repository.dart';

void main() {
  testWidgets('filters experiments by tag and searches tag names', (
    tester,
  ) async {
    final vm =
        ExperimentViewModel(ExperimentRepository(), ObservationRepository())
          ..items = [
            Experiment(
              title: 'Microscope log',
              subject: 'Biology',
              objective: 'Inspect cells',
              tags: const ['optics'],
              updatedAt: DateTime(2026, 1, 1).toIso8601String(),
            ),
            Experiment(
              title: 'Resin test',
              subject: 'Materials',
              objective: 'Test curing',
              tags: const ['chemistry'],
              updatedAt: DateTime(2026, 1, 2).toIso8601String(),
            ),
          ];

    await tester.pumpWidget(MaterialApp(home: ExperimentListScreen(vm: vm)));
    expect(find.text('Microscope log'), findsOneWidget);
    expect(find.text('Resin test'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'optics'));
    await tester.pumpAndSettle();
    expect(find.text('Microscope log'), findsOneWidget);
    expect(find.text('Resin test'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All tags'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'chem');
    await tester.pumpAndSettle();
    expect(find.text('Microscope log'), findsNothing);
    expect(find.text('Resin test'), findsOneWidget);

    vm.dispose();
  });
}
