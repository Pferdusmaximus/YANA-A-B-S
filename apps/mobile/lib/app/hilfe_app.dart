import 'package:flutter/material.dart';

import '../core/language/app_language.dart';
import '../core/language/l10n.dart';
import '../einstellungen.dart';
import '../features/help/logic/help_filter.dart';
import '../frauenhaus.dart';
import '../hilfestellen.dart';
import '../menu_ansicht.dart';
import '../psychische_hs.dart';
import '../rechtliche_hs.dart';
import '../standortfreigabe.dart';
import '../system_language.dart';
import 'app_shell.dart';
import 'app_theme.dart';

class HilfeApp extends StatefulWidget {
  const HilfeApp({super.key, this.initialRoute = '/'});

  final String initialRoute;

  @override
  State<HilfeApp> createState() => _HilfeAppState();
}

class _HilfeAppState extends State<HilfeApp> {
  final AppLanguageController _language = AppLanguageController.instance;

  @override
  void initState() {
    super.initState();
    _language.addListener(_update);
  }

  @override
  void dispose() {
    _language.removeListener(_update);
    super.dispose();
  }

  void _update() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      // Gewählte Sprache + alle Übersetzungen (eigene Texte aus lib/l10n und
      // die Standardtexte von Flutter, z. B. „Zurück“-Tooltips).
      locale: _language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      initialRoute: widget.initialRoute,
      routes: {
        '/': (_) => const HomeShell(),
        StartMenu.hilfetelefon: (context) => HelpFacilityScreen(
          title: context.l10n.categoryHotline,
          info: context.l10n.infoHotline,
          onlyCategory: HelpCategories.hotline,
        ),
        StartMenu.alleHilfestellen: (context) => HelpFacilityScreen(
          title: context.l10n.categoryAll,
          info: context.l10n.infoAll,
        ),
        StartMenu.frauenhaeuser: (_) => const FrauenhausScreen(),
        StartMenu.psychischeUnterstuetzung: (_) =>
            const PsychischeHilfeScreen(),
        StartMenu.rechtlicheHilfe: (_) => const RechtlicheHilfeScreen(),
        for (final path in Einstellungen.alle)
          if (path != Einstellungen.standortfreigabe &&
              path != Einstellungen.systemsprache)
            path: (context) => EinstellungFolgtScreen(
              title: Einstellungen.titel(context.l10n, path),
            ),
        Einstellungen.standortfreigabe: (_) => const StandortfreigabeScreen(),
        Einstellungen.systemsprache: (_) => const SystemLanguageScreen(),
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        useMaterial3: true,
      ),
    );
  }
}
