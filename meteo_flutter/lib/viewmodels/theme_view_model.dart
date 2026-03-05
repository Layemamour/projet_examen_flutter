import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeViewModel extends StateNotifier<ThemeMode> {
  ThemeViewModel(this._prefs) : super(_readInitialTheme(_prefs));

  static const String _themeKey = 'theme_mode';
  final SharedPreferences _prefs;

  static ThemeMode _readInitialTheme(SharedPreferences prefs) {
    final String value = prefs.getString(_themeKey) ?? 'system';
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> toggleTheme() async {
    final ThemeMode next = switch (state) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    state = next;
    final String serialized = switch (next) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(_themeKey, serialized);
  }
}
