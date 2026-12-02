import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lablog/core/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('migrates the saved theme and persists system appearance', () async {
    SharedPreferences.setMockInitialValues({'dark_theme': true});
    final controller = ThemeController();
    await controller.initialized;

    expect(controller.mode, ThemeMode.dark);
    await controller.setMode(ThemeMode.system);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('theme_mode'), 'system');
    expect(preferences.containsKey('dark_theme'), isFalse);
    expect(controller.mode, ThemeMode.system);
    controller.dispose();
  });
}
