import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yana/app/hilfe_app.dart';
import 'package:yana/core/language/app_language.dart';
import 'package:yana/einstellungen.dart';
import 'package:yana/l10n/app_localizations.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppLanguageController.instance.setLocale(const Locale('de'));
  });

  test('jede angebotene Sprache hat eine Übersetzung', () {
    final translated = AppLocalizations.supportedLocales
        .map((l) => l.languageCode)
        .toSet();
    for (final option in AppLanguageController.options) {
      expect(translated, contains(option.locale.languageCode));
    }
  });

  testWidgets('Sprachwechsel ändert die Texte der App', (tester) async {
    await tester.pumpWidget(const HilfeApp());
    await tester.pumpAndSettle();
    expect(find.text('Notfall'), findsOneWidget);

    await AppLanguageController.instance.setLocale(const Locale('en'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency'), findsOneWidget);
    expect(find.text('Notfall'), findsNothing);

    await AppLanguageController.instance.setLocale(const Locale('tr'));
    await tester.pumpAndSettle();
    expect(find.text('Acil durum'), findsOneWidget);
  });

  testWidgets('Sprache in den Einstellungen wählen und speichern',
      (tester) async {
    await tester.pumpWidget(
      const HilfeApp(initialRoute: Einstellungen.systemsprache),
    );
    await tester.pumpAndSettle();
    expect(find.text('Wähle die Sprache für YANA.'), findsOneWidget);

    await tester.tap(find.text('Polski'));
    await tester.pump();
    await tester.tap(find.text('Sprache speichern'));
    await tester.pumpAndSettle();

    expect(find.text('Wybierz język aplikacji YANA.'), findsOneWidget);
    expect(find.text('Język zapisany'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('yana_language'), 'pl');
  });
}
