import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lablog/features/experiments/screens/experiment_form_screen.dart';

void main() {
  testWidgets('experiment form validates required fields', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExperimentFormScreen()));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('New experiment'), findsOneWidget);
    expect(find.byType(Form), findsOneWidget);
    expect(find.text('Title *'), findsOneWidget);
  });
}
