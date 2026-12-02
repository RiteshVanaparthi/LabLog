import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  ThemeController() {
    _initialized = _load();
  }

  late final Future<void> _initialized;
  Future<void> get initialized => _initialized;
  ThemeMode mode = ThemeMode.system;

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final storedMode = preferences.getString('theme_mode');
    if (storedMode != null) {
      mode = ThemeMode.values.firstWhere(
        (value) => value.name == storedMode,
        orElse: () => ThemeMode.system,
      );
    } else if (preferences.containsKey('dark_theme')) {
      mode = preferences.getBool('dark_theme') == true
          ? ThemeMode.dark
          : ThemeMode.light;
      await preferences.remove('dark_theme');
    }
    notifyListeners();
  }

  Future<void> setMode(ThemeMode value) async {
    await initialized;
    mode = value;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('theme_mode', value.name);
  }
}
