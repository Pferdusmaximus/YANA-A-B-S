import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../einstellungen.dart';
import '../features/help/logic/help_filter.dart';
import '../frauenhaus.dart';
import '../hilfestellen.dart';
import '../menu_ansicht.dart';
import '../psychische_hs.dart';
import '../rechtliche_hs.dart';
import '../standortfreigabe.dart';
import '../system_language.dart';
import '../core/language/app_language.dart';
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
      title: 'Hilfe-App',
      debugShowCheckedModeBanner: false,
      locale: _language.locale,
      supportedLocales: AppLanguageController.options
          .map((option) => option.locale)
          .toList(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (locale, supportedLocales) {
        if (locale == null) return _language.locale;
        for (final supported in supportedLocales) {
          if (supported.languageCode == locale.languageCode) return supported;
        }
        return _language.locale;
      },
      initialRoute: widget.initialRoute,
      routes: {
        '/': (_) => const HomeShell(),
        StartMenu.hilfetelefon.$2: (_) => HelpFacilityScreen(
          title: StartMenu.hilfetelefon.$1,
          info: StartMenu.hilfetelefon.$3,
          onlyCategory: HelpCategories.hotline,
        ),
        StartMenu.alleHilfestellen.$2: (_) => HelpFacilityScreen(
          title: StartMenu.alleHilfestellen.$1,
          info: StartMenu.alleHilfestellen.$3,
        ),
        '/frauenhaeuser': (_) => const FrauenhausScreen(),
        '/psychische-unterstuetzung': (_) => const PsychischeHilfeScreen(),
        '/rechtliche-hilfe': (_) => const RechtlicheHilfeScreen(),
        for (final e in Einstellungen.alle)
          if (e != Einstellungen.standortfreigabe &&
              e != Einstellungen.systemsprache)
            e.$2: (_) => EinstellungFolgtScreen(title: e.$1),
        Einstellungen.standortfreigabe.$2: (_) =>
            const StandortfreigabeScreen(),
        Einstellungen.systemsprache.$2: (_) => const SystemLanguageScreen(),
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        useMaterial3: true,
      ),
    );
  }
}
