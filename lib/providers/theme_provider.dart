import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  Color _primaryColor = Colors.pink; // color base inicial

  ThemeData get themeData => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primaryColor,
          brightness: _isDarkMode ? Brightness.dark : Brightness.light,
        ),
        useMaterial3: true,
      );

  Color get primaryColor => _primaryColor;
  bool get isDarkMode => _isDarkMode;

  // 🌈 Cambiar color principal del tema
  void updateColor(Color color) {
    _primaryColor = color;
    notifyListeners();
  }

  // 🌙 Alternar modo oscuro / claro
  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }
}
