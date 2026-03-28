import 'package:flutter/material.dart';

class ColorProvider extends ChangeNotifier {
  Color primaryColor = Colors.pink; // Color base
  bool darkMode = false;            // Modo oscuro

  void setColor(Color newColor) {
    primaryColor = newColor;
    notifyListeners();
  }

  void toggleDarkMode(bool isOn) {
    darkMode = isOn;
    notifyListeners();
  }
}
