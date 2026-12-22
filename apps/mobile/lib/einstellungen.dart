import 'package:flutter/material.dart';

import 'app/app_theme.dart';

/// Inhalt der Einstellungsseite: Liste der Einstellungs-Buttons.
/// Die Funktionen der einzelnen Buttons werden hier umgesetzt.
class Einstellungen extends StatelessWidget {
  const Einstellungen({super.key});

  // (Titel, Pfad) – öffentlich, damit hilfe_app.dart die Routen registrieren kann.
  static const datenschutz = ('Datenschutz', '/einstellungen/datenschutz');
  static const barrierefreiheit = (
    'Barrierefreiheit',
    '/einstellungen/barrierefreiheit',
  );
  static const standortfreigabe = (
    'Standortfreigabe',
    '/einstellungen/standortfreigabe',
  );
  static const systemsprache = (
    'Systemsprache',
    '/einstellungen/systemsprache',
  );
  static const darkmode = ('Darkmode', '/einstellungen/darkmode');
  static const ueberDieApp = ('Über die App', '/einstellungen/ueber-die-app');

  static const alle = [
    datenschutz,
    barrierefreiheit,
    standortfreigabe,
    systemsprache,
    darkmode,
    ueberDieApp,
  ];

  // ---- Button-Funktionen ----

  void _datenschutz(BuildContext context) =>
      Navigator.pushNamed(context, datenschutz.$2);

  void _barrierefreiheit(BuildContext context) =>
      Navigator.pushNamed(context, barrierefreiheit.$2);

  void _standortfreigabe(BuildContext context) =>
      Navigator.pushNamed(context, standortfreigabe.$2);

  void _systemsprache(BuildContext context) =>
      Navigator.pushNamed(context, systemsprache.$2);

  void _darkmode(BuildContext context) =>
      Navigator.pushNamed(context, darkmode.$2);

  void _ueberDieApp(BuildContext context) =>
      Navigator.pushNamed(context, ueberDieApp.$2);

  @override
  Widget build(BuildContext context) {
    final entries = <(String, IconData, void Function(BuildContext))>[
      (datenschutz.$1, Icons.privacy_tip_outlined, _datenschutz),
      (barrierefreiheit.$1, Icons.accessibility_new, _barrierefreiheit),
      (standortfreigabe.$1, Icons.location_on_outlined, _standortfreigabe),
      (systemsprache.$1, Icons.language_outlined, _systemsprache),
      (darkmode.$1, Icons.dark_mode_outlined, _darkmode),
      (ueberDieApp.$1, Icons.info_outline, _ueberDieApp),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(6),
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => entry.$3(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Icon(entry.$2, color: yanaPurple),
                      const SizedBox(width: 12),
                      Expanded(child: Text(entry.$1)),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Platzhalter-Seite für die einzelnen Einstellungen, bis der Inhalt folgt.
class EinstellungFolgtScreen extends StatelessWidget {
  const EinstellungFolgtScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: const Center(child: Text('folgt')),
  );
}
