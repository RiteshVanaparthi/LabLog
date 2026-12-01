import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:lablog/core/database/app_database.dart';
import 'package:lablog/features/dashboard/dashboard_screen.dart';
import 'package:lablog/features/experiments/data/experiment_repository.dart';
import 'package:lablog/features/experiments/viewmodels/experiment_view_model.dart';
import 'package:lablog/features/observations/data/observation_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'dashboard opens new experiment form and validates required fields',
    (tester) async {
      sqfliteFfiInit();
      final database = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
          onCreate: (db, _) => AppDatabase.createSchema(db),
        ),
      );
      addTearDown(() => database.close());
      final vm = ExperimentViewModel(
        ExperimentRepository(database: database),
        ObservationRepository(database: database),
      );
      await vm.load();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: vm,
          child: MaterialApp(home: DashboardScreen(vm: vm)),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Your notebook is ready'), findsOneWidget);

      await tester.tap(find.text('New experiment'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('New experiment'), findsWidgets);
      await tester.tap(find.text('Save experiment'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Please enter a title.'), findsOneWidget);
      expect(find.text('Please enter a subject.'), findsOneWidget);
      expect(find.text('Please enter an objective.'), findsOneWidget);
    },
  );
}
