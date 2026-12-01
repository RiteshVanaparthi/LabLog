import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lablog/features/experiments/screens/experiment_form_screen.dart';

void main() {
  testWidgets('experiment form validates required fields', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExperimentFormScreen()));
    await tester.pumpAndSettle();
    expect(find.text('New experiment'), findsOneWidget);
    expect(find.byType(Form), findsOneWidget);
    expect(find.text('Title *'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Save experiment'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save experiment'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a title.'), findsOneWidget);
    expect(find.text('Please enter a subject.'), findsOneWidget);
    expect(find.text('Please enter an objective.'), findsOneWidget);
  });
}
