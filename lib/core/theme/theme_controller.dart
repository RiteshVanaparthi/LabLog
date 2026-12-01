import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  ThemeController() {
    _load();
  }
  ThemeMode mode = ThemeMode.light;
  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    mode = preferences.getBool('dark_theme') == true
        ? ThemeMode.dark
        : ThemeMode.light;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    mode = value ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('dark_theme', value);
  }
}
