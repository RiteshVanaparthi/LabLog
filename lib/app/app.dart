import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/experiments/viewmodels/experiment_view_model.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../core/theme/theme_controller.dart';

class LabLogApp extends StatelessWidget {
  const LabLogApp({super.key});

  @override
  Widget build(BuildContext context) => Consumer<ThemeController>(
    builder: (context, theme, _) => MaterialApp(
      title: 'LabLog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B5B),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F8F6),
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B5B),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: theme.mode,
      home: Consumer<ExperimentViewModel>(
        builder: (_, vm, _) => DashboardScreen(vm: vm),
      ),
    ),
  );
}
