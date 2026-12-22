import 'package:flutter/material.dart';

import 'app/profile_settings.dart';
import 'core/language/l10n.dart';

class StartMenu extends StatelessWidget {
  const StartMenu({super.key});

  // Pfade der Menüeinträge – öffentlich, damit hilfe_app.dart die Routen
  // registrieren kann. Titel und Infotexte kommen aus den Übersetzungen
  // (lib/l10n/app_<sprache>.arb).
  static const alleHilfestellen = '/alle-hilfestellen';
  static const hilfetelefon = '/hilfetelefon';
  static const frauenhaeuser = '/frauenhaeuser';
  static const psychischeUnterstuetzung = '/psychische-unterstuetzung';
  static const rechtlicheHilfe = '/rechtliche-hilfe';

  /// (Titel, Pfad) in der Reihenfolge des Menüs.
  static List<(String, String)> _entries(AppLocalizations l) => [
    (l.categoryAll, alleHilfestellen),
    (l.categoryHotline, hilfetelefon),
    (l.categoryShelters, frauenhaeuser),
    (l.categoryMental, psychischeUnterstuetzung),
    (l.categoryLegal, rechtlicheHilfe),
  ];

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Drawer(
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.startMenu,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              for (final entry in _entries(l))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () {
                        Navigator.pop(context); // Drawer schließen
                        Navigator.pushNamed(context, entry.$2);
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        child: Text(entry.$1),
                      ),
                    ),
                  ),
                ),
              const Spacer(),
              Align(
                alignment: Alignment.bottomRight,
                child: IconButton(
                  tooltip: l.settings,
                  icon: const Icon(Icons.settings),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
