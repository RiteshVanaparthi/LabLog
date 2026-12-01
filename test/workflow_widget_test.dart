import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lablog/features/experiments/screens/experiment_form_screen.dart';

void main() {
  testWidgets('experiment form validates required fields', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExperimentFormScreen()));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.text('Save experiment'));
    await tester.pump();
    await tester.tap(find.text('Save experiment'));
    await tester.pump();

    expect(find.text('Please enter a title.'), findsOneWidget);
    expect(find.text('Please enter a subject.'), findsOneWidget);
    expect(find.text('Please enter an objective.'), findsOneWidget);
  });
}
