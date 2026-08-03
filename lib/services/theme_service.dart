import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ThemeService extends ChangeNotifier {
  ThemeService._() {
    _loadTheme();
  }

  static final ThemeService instance =
      ThemeService._();

  bool _isDark = false;

  bool get isDark => _isDark;

  ThemeMode get themeMode =>
      _isDark ? ThemeMode.dark : ThemeMode.light;

  void _loadTheme() {
    if (!Hive.isBoxOpen('theme')) return;
    final box = Hive.box('theme');
    _isDark = box.get(
      'dark_mode',
      defaultValue: false,
    );
  }

  Future<void> toggleTheme(bool value) async {
    _isDark = value;

    if (Hive.isBoxOpen('theme')) {
      final box = Hive.box('theme');
      await box.put(
        'dark_mode',
        value,
      );
    }

    notifyListeners();
  }
}