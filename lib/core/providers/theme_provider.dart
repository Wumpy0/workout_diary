import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final themeModeProvider = NotifierProvider<ThemeController, ThemeMode>(
  ThemeController.new,
);

class ThemeController extends Notifier<ThemeMode> {
  static const _key = 'darkMode';
  final ThemeMode _initialMode;
  final SharedPreferencesAsync? _preferences;

  ThemeController({
    ThemeMode initialMode = ThemeMode.dark,
    SharedPreferencesAsync? preferences,
  })  : _initialMode = initialMode,
        _preferences = preferences;

  static Future<ThemeMode> load({SharedPreferencesAsync? preferences}) async {
    try {
      final dark =
          await (preferences ?? SharedPreferencesAsync()).getBool(_key);
      return dark == false ? ThemeMode.light : ThemeMode.dark;
    } catch (_) {
      return ThemeMode.dark;
    }
  }

  @override
  ThemeMode build() {
    return _initialMode;
  }

  Future<void> toggle() async {
    final dark = state != ThemeMode.dark;
    state = dark ? ThemeMode.dark : ThemeMode.light;
    await (_preferences ?? SharedPreferencesAsync()).setBool(_key, dark);
  }
}
