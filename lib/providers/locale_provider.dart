import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider with ChangeNotifier {
  static const LOCALE_KEY = 'locale';

  // (الافتراضي هو "ar" - عربي)
  Locale _locale = const Locale('ar');

  Locale get locale => _locale;

  LocaleProvider() {
    // أول ما التطبيق يفتح، اقرا اللغة المحفوظة
    getSavedLocale();
  }

  void setLocale(Locale newLocale) {
    if (_locale == newLocale) return; // (متعملش حاجة لو هي نفس اللغة)

    _locale = newLocale;
    saveLocale(); // احفظ الاختيار
    notifyListeners(); // بلّغ التطبيق
  }

  Future<void> saveLocale() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(LOCALE_KEY, _locale.languageCode);
  }

  Future<void> getSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(LOCALE_KEY);

    if (savedCode != null) {
      _locale = Locale(savedCode);
    }
    // (لو ملقاش حاجة، هيفضل على الافتراضي "ar")
    notifyListeners();
  }
}