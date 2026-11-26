import "dart:async";
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalization {
  final Locale locale;

  AppLocalization(this.locale);

  static AppLocalization? of(BuildContext context) {
    return Localizations.of<AppLocalization>(context, AppLocalization);
  }

  static const LocalizationsDelegate<AppLocalization> delegate = AppLocalizationDelegate();

  Map<String, String> _localizedStrings = {};
  Map<String, String> _fallbackStrings = {};

  Future<bool> load() async {
    String jsonString = await rootBundle.loadString('assets/lang/${locale.languageCode}.json');
    Map<String, dynamic> jsonMap = json.decode(jsonString);

    _localizedStrings = jsonMap.map((key, value) {
      return MapEntry(key, value.toString());
    });

    if (locale.languageCode != 'en') {
      String enString = await rootBundle.loadString('assets/lang/en.json');
      Map<String, dynamic> enMap = json.decode(enString);
      _fallbackStrings = enMap.map((key, value) => MapEntry(key, value.toString()));
    }

    return true;
  }

  String? translate(String key) {
    return _localizedStrings[key] ?? _fallbackStrings[key];
  }

  /// Safe translation lookup with an optional fallback string.
  String tr(String key, [String? fallback]) {
    return _localizedStrings[key] ?? _fallbackStrings[key] ?? fallback ?? key;
  }
  
}

class AppLocalizationDelegate extends LocalizationsDelegate<AppLocalization> {
  const AppLocalizationDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'mr', 'hi', 'ka'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalization> load(Locale locale) async {
    AppLocalization localization = AppLocalization(locale);
    await localization.load();
    return localization;
  }

  @override
  bool shouldReload(LocalizationsDelegate<AppLocalization> old) => false;
}
