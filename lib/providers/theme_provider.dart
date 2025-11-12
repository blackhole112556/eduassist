import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  static const THEME_MODE_KEY = 'theme_mode';
  static const PRIMARY_COLOR_KEY = 'primary_color';
  static const OBSCURE_DELAY_KEY = 'obscure_delay';

  ThemeMode _themeMode = ThemeMode.system;
  MaterialColor _primaryColor = Colors.purple;
  int _obscureDelay = 3;

  ThemeMode get themeMode => _themeMode;
  MaterialColor get primaryColor => _primaryColor;
  int get obscureDelay => _obscureDelay;

  ThemeProvider() {
    getPreferences();
  }

  // --- (جديد) دالة "الحفظ الصامت" (عشان "لاحقاً") ---
  Future<void> saveThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt(THEME_MODE_KEY, _themeMode.index);
    // (لاحظ: مفيش notifyListeners هنا)
  }

  // --- (تعديل) الدوال دي بقت "بتحفظ" و "تبلغ" ---
  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    savePreferences(); // (بقى بيحفظ)
    notifyListeners(); // (وبلغ)
  }

  void setPrimaryColor(MaterialColor color) {
    if (_primaryColor == color) return;
    _primaryColor = color;
    savePreferences(); // (بقى بيحفظ)
    notifyListeners(); // (وبلغ)
  }

  void setObscureDelay(int seconds) {
    if (_obscureDelay == seconds) return;
    _obscureDelay = seconds;
    savePreferences(); // (بقى بيحفظ)
    notifyListeners();
  }

  // --- دوال الحفظ والقراءة ---

  Future<void> savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt(THEME_MODE_KEY, _themeMode.index);
    prefs.setInt(PRIMARY_COLOR_KEY, _primaryColor.value);
    prefs.setInt(OBSCURE_DELAY_KEY, _obscureDelay);
  }

  Future<void> getPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final themeIndex = prefs.getInt(THEME_MODE_KEY) ?? 0;
    _themeMode = ThemeMode.values[themeIndex];

    final colorValue = prefs.getInt(PRIMARY_COLOR_KEY) ?? Colors.purple.value;
    _primaryColor = _findMaterialColor(colorValue);

    _obscureDelay = prefs.getInt(OBSCURE_DELAY_KEY) ?? 3;

    notifyListeners();
  }

  MaterialColor _findMaterialColor(int colorValue) {
    final List<MaterialColor> availableColors = [
      Colors.purple, Colors.blue, Colors.green, Colors.red,
      Colors.orange, Colors.teal, Colors.indigo, Colors.brown,
    ];
    return availableColors.firstWhere(
          (color) => color.value == colorValue,
      orElse: () => Colors.purple,
    );
  }
}