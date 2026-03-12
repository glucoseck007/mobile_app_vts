import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/material.dart';

class ThemePersistence {
  static const String _themeKey = 'app_theme_mode';
  static const _storage = FlutterSecureStorage();

  static Future<ThemeMode> getThemeMode() async {
    try {
      final themeString = await _storage.read(key: _themeKey);
      if (themeString != null) {
        return ThemeMode.values.firstWhere(
          (mode) => mode.toString() == themeString,
          orElse: () => ThemeMode.system,
        );
      }
    } catch (e) {
      // If there's any error reading from storage, default to system
    }
    return ThemeMode.system;
  }

  static Future<void> saveThemeMode(ThemeMode themeMode) async {
    try {
      await _storage.write(key: _themeKey, value: themeMode.toString());
    } catch (e) {
      // Handle storage errors gracefully
    }
  }
}

// Provider for persistent theme mode
final persistentThemeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>(
  (ref) {
    return ThemeNotifier();
  },
);

class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.system) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    state = await ThemePersistence.getThemeMode();
  }

  Future<void> setTheme(ThemeMode themeMode) async {
    state = themeMode;
    await ThemePersistence.saveThemeMode(themeMode);
  }
}
