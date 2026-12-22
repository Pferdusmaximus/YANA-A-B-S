import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLanguageOption {
  const AppLanguageOption({required this.locale, required this.nativeName});

  final Locale locale;
  final String nativeName;
}

class AppLanguageController extends ChangeNotifier {
  AppLanguageController._();

  static final instance = AppLanguageController._();
  static const _preferenceKey = 'yana_language';

  static const options = [
    AppLanguageOption(locale: Locale('de'), nativeName: 'Deutsch'),
    AppLanguageOption(locale: Locale('en'), nativeName: 'English'),
    AppLanguageOption(locale: Locale('tr'), nativeName: 'Türkçe'),
    AppLanguageOption(locale: Locale('ru'), nativeName: 'Русский'),
    AppLanguageOption(locale: Locale('pl'), nativeName: 'Polski'),
  ];

  Locale _locale = const Locale('de');

  Locale get locale => _locale;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_preferenceKey);
    if (code == null) {
      final systemCode =
          WidgetsBinding.instance.platformDispatcher.locale.languageCode;
      final systemOption = options.where(
        (item) => item.locale.languageCode == systemCode,
      );
      if (systemOption.isNotEmpty) _locale = systemOption.first.locale;
      return;
    }
    final option = options.where((item) => item.locale.languageCode == code);
    if (option.isEmpty) return;
    _locale = option.first.locale;
  }

  Future<void> setLocale(Locale locale) async {
    final exists = options.any(
      (item) => item.locale.languageCode == locale.languageCode,
    );
    if (!exists) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_preferenceKey, locale.languageCode);
    _locale = locale;
    notifyListeners();
  }
}
