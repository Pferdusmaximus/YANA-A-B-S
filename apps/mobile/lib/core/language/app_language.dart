import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLanguageOption {
  const AppLanguageOption({required this.locale, required this.nativeName});

  final Locale locale;
  final String nativeName;
}

/// Hält die gewählte App-Sprache und speichert sie auf dem Gerät.
///
/// Ändert sich die Sprache, baut sich die ganze App (MaterialApp in
/// hilfe_app.dart) mit der neuen Sprache neu auf.
class AppLanguageController extends ChangeNotifier {
  AppLanguageController._();

  static final instance = AppLanguageController._();
  static const _preferenceKey = 'yana_language';

  /// Für jede Sprache hier muss es eine Datei lib/l10n/app_<code>.arb geben.
  static const options = [
    AppLanguageOption(locale: Locale('de'), nativeName: 'Deutsch'),
    AppLanguageOption(locale: Locale('en'), nativeName: 'English'),
    AppLanguageOption(locale: Locale('tr'), nativeName: 'Türkçe'),
    AppLanguageOption(locale: Locale('ru'), nativeName: 'Русский'),
    AppLanguageOption(locale: Locale('pl'), nativeName: 'Polski'),
  ];

  Locale _locale = const Locale('de');

  Locale get locale => _locale;

  Locale? _find(String? code) {
    for (final option in options) {
      if (option.locale.languageCode == code) return option.locale;
    }
    return null;
  }

  /// Gespeicherte Sprache laden, sonst die Gerätesprache (falls unterstützt),
  /// sonst Deutsch. Darf die App nie am Starten hindern.
  Future<void> load() async {
    String? saved;
    try {
      final prefs = await SharedPreferences.getInstance();
      saved = prefs.getString(_preferenceKey);
    } catch (e) {
      debugPrint('Sprache konnte nicht geladen werden: $e');
    }
    final systemCode =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    _locale = _find(saved) ?? _find(systemCode) ?? const Locale('de');
  }

  /// Sprache sofort umstellen und anschließend dauerhaft speichern.
  Future<void> setLocale(Locale locale) async {
    final match = _find(locale.languageCode);
    if (match == null) return;

    _locale = match;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_preferenceKey, match.languageCode);
    } catch (e) {
      // Sprache gilt dann nur bis zum Neustart der App.
      debugPrint('Sprache konnte nicht gespeichert werden: $e');
    }
  }
}
