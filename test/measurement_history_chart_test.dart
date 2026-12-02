import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lablog/features/experiments/screens/experiment_detail_screen.dart';
import 'package:lablog/features/observations/models/observation.dart';

void main() {
  testWidgets('switches between measurement histories', (tester) async {
    final chart = MeasurementHistoryChart(
      items: [
        Observation(
          experimentId: 1,
          observedAt: DateTime(2026, 1, 1).toIso8601String(),
          measurements: const [
            Measurement(name: 'Temperature', value: 20),
            Measurement(name: 'Pressure', value: 100),
          ],
        ),
        Observation(
          experimentId: 1,
          observedAt: DateTime(2026, 1, 2).toIso8601String(),
          measurements: const [
            Measurement(name: 'Temperature', value: 22),
            Measurement(name: 'Pressure', value: 102),
          ],
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp(home: Scaffold(body: chart)));
    expect(find.text('Temperature history'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pressure').last);
    await tester.pumpAndSettle();

    expect(find.text('Pressure history'), findsOneWidget);
  });

  testWidgets('hides the chart when no measurement has a history', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MeasurementHistoryChart(
            items: [
              Observation(
                experimentId: 1,
                observedAt: DateTime(2026, 1, 1).toIso8601String(),
                measurements: const [
                  Measurement(name: 'Temperature', value: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(DropdownButton<String>), findsNothing);
    expect(find.text('Temperature history'), findsNothing);
  });
}
