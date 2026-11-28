import 'package:flutter/material.dart';

class UiPreferences extends ChangeNotifier {
  UiPreferences._();

  static final UiPreferences instance = UiPreferences._();

  ThemeMode _themeMode = ThemeMode.light;
  bool _sidebarExpanded = true;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get sidebarExpanded => _sidebarExpanded;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void toggleSidebar() {
    _sidebarExpanded = !_sidebarExpanded;
    notifyListeners();
  }

  void setSidebarExpanded(bool expanded) {
    if (_sidebarExpanded == expanded) return;
    _sidebarExpanded = expanded;
    notifyListeners();
  }

  void resetForTest() {
    _themeMode = ThemeMode.light;
    _sidebarExpanded = true;
    notifyListeners();
  }
}
