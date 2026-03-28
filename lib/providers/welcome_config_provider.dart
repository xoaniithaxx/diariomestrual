import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WelcomeConfigProvider extends ChangeNotifier {
  // 🎨 Variables personalizables
  Color _primaryColor = const Color(0xFFC7007A);
  bool _darkMode = false;
  String _appTitle = "Personaliza tu aplicación";
  IconData _iconData = Icons.local_florist; // 🌸 Ícono por defecto

  // Getters
  Color get primaryColor => _primaryColor;
  bool get darkMode => _darkMode;
  String get appTitle => _appTitle;
  IconData get iconData => _iconData;

  WelcomeConfigProvider() {
    _loadPreferences();
  }

  // 🧠 Cargar preferencias guardadas
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final colorValue = prefs.getInt('welcome_primaryColor');
    final dark = prefs.getBool('welcome_darkMode');
    final title = prefs.getString('welcome_appTitle');

    final iconCodePoint = prefs.getInt('welcome_icon_code');
    final iconFontFamily = prefs.getString('welcome_icon_font');

    if (colorValue != null) _primaryColor = Color(colorValue);
    if (dark != null) _darkMode = dark;
    if (title != null) _appTitle = title;

    // ✔ reconstruimos el IconData completo
    if (iconCodePoint != null) {
      _iconData = IconData(
        iconCodePoint,
        fontFamily: iconFontFamily ?? 'MaterialIcons',
      );
    }

    notifyListeners();
  }

  // 🎨 Cambiar color principal
  Future<void> updateColor(Color newColor) async {
    _primaryColor = newColor;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('welcome_primaryColor', newColor.value);
    notifyListeners();
  }

  // 🌙 Activar/desactivar modo oscuro
  Future<void> toggleDarkMode(bool value) async {
    _darkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('welcome_darkMode', value);
    notifyListeners();
  }

  // ✏️ Cambiar título personalizado
  Future<void> updateTitle(String newTitle) async {
    _appTitle = newTitle;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('welcome_appTitle', newTitle);
    notifyListeners();
  }

  // 🌸 Cambiar ícono principal
  Future<void> updateIcon(IconData newIcon) async {
    _iconData = newIcon;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('welcome_icon_code', newIcon.codePoint);
    await prefs.setString('welcome_icon_font', newIcon.fontFamily ?? 'MaterialIcons');

    notifyListeners();
  }
}

