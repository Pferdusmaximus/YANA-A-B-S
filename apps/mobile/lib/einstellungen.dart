import 'package:flutter/material.dart';

import 'app/app_theme.dart';
import 'core/language/l10n.dart';

/// Inhalt der Einstellungsseite: Liste der Einstellungs-Buttons.
/// Die Funktionen der einzelnen Buttons werden hier umgesetzt.
class Einstellungen extends StatelessWidget {
  const Einstellungen({super.key});

  // Pfade – öffentlich, damit hilfe_app.dart die Routen registrieren kann.
  static const datenschutz = '/einstellungen/datenschutz';
  static const barrierefreiheit = '/einstellungen/barrierefreiheit';
  static const standortfreigabe = '/einstellungen/standortfreigabe';
  static const systemsprache = '/einstellungen/systemsprache';
  static const darkmode = '/einstellungen/darkmode';
  static const ueberDieApp = '/einstellungen/ueber-die-app';

  static const alle = [
    datenschutz,
    barrierefreiheit,
    standortfreigabe,
    systemsprache,
    darkmode,
    ueberDieApp,
  ];

  /// Übersetzter Titel einer Einstellung.
  static String titel(AppLocalizations l, String path) => switch (path) {
    datenschutz => l.settingPrivacy,
    barrierefreiheit => l.settingAccessibility,
    standortfreigabe => l.settingLocation,
    systemsprache => l.settingLanguage,
    darkmode => l.settingDarkmode,
    ueberDieApp => l.settingAbout,
    _ => path,
  };

  static const _icons = {
    datenschutz: Icons.privacy_tip_outlined,
    barrierefreiheit: Icons.accessibility_new,
    standortfreigabe: Icons.location_on_outlined,
    systemsprache: Icons.language_outlined,
    darkmode: Icons.dark_mode_outlined,
    ueberDieApp: Icons.info_outline,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final path in alle)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(6),
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => Navigator.pushNamed(context, path),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Icon(_icons[path], color: yanaPurple),
                      const SizedBox(width: 12),
                      Expanded(child: Text(titel(l, path))),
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
    body: Center(child: Text(context.l10n.comingSoon)),
  );
}
