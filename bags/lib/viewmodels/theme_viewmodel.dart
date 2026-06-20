import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeViewModel extends ChangeNotifier {
  static const String _key = 'dark_mode';
  final SharedPreferences _prefs;
  late ThemeMode _themeMode;

  ThemeViewModel(this._prefs) {
    _themeMode = _prefs.getBool(_key) == true ? ThemeMode.dark : ThemeMode.light;
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> toggleTheme() async {
    _themeMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    await _prefs.setBool(_key, isDarkMode);
    notifyListeners();
  }
}
