import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'core/theme/theme_controller.dart';
import 'features/experiments/data/experiment_repository.dart';
import 'features/experiments/viewmodels/experiment_view_model.dart';
import 'features/observations/data/observation_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => ExperimentRepository()),
        Provider(create: (_) => ObservationRepository()),
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(
          create: (context) => ExperimentViewModel(
            context.read<ExperimentRepository>(),
            context.read<ObservationRepository>(),
          )..load(),
        ),
      ],
      child: const LabLogApp(),
    ),
  );
}
