import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  static const _langCodeKey = 'selected_language_code';
  static const _countryCodeKey = 'selected_country_code';

  Locale _currentLocale = const Locale('en', 'US');
  bool _hasChosenLanguage = false;

  Locale get currentLocale => _currentLocale;
  bool get hasChosenLanguage => _hasChosenLanguage;

  /// Loads the previously saved locale from SharedPreferences on app startup.
  Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString(_langCodeKey);
    final countryCode = prefs.getString(_countryCodeKey);
    if (langCode != null && langCode.isNotEmpty) {
      _currentLocale = Locale(langCode, countryCode ?? '');
      _hasChosenLanguage = true;
    }
  }

  /// Updates the active locale and persists it to SharedPreferences.
  Future<void> changeLanguage(Locale locale) async {
    _currentLocale = locale;
    _hasChosenLanguage = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langCodeKey, locale.languageCode);
    await prefs.setString(_countryCodeKey, locale.countryCode ?? '');
  }
}
