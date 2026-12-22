import 'package:flutter/material.dart';

import '../einstellungen.dart';
import '../features/help/logic/help_filter.dart';
import '../frauenhaus.dart';
import '../hilfestellen.dart';
import '../menu_ansicht.dart';
import '../psychische_hs.dart';
import '../rechtliche_hs.dart';
import '../standortfreigabe.dart';
import 'app_shell.dart';
import 'app_theme.dart';

class HilfeApp extends StatelessWidget {
  const HilfeApp({super.key, this.initialRoute = '/'});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hilfe-App',
      debugShowCheckedModeBanner: false,
      initialRoute: initialRoute,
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
          if (e != Einstellungen.standortfreigabe)
            e.$2: (_) => EinstellungFolgtScreen(title: e.$1),
        Einstellungen.standortfreigabe.$2: (_) =>
            const StandortfreigabeScreen(),
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        useMaterial3: true,
      ),
    );
  }
}
