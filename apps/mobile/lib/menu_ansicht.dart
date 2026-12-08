import 'package:flutter/material.dart';

import 'app/profile_settings.dart';

class StartMenu extends StatelessWidget {
  const StartMenu({super.key});

  // (Titel, Endpoint, Allgemeine Informationen)
  // Öffentlich, damit die Homeansicht dieselben Einträge öffnen kann.
  static const hilfetelefon = (
    'Hilfetelefon',
    '/hilfetelefon',
    'Hilfetelefone sind Telefonnummern, unter denen du schnell und meist '
        'kostenlos mit geschulten Beraterinnen und Beratern sprechen kannst.\n\n'
        'Wofür kann ich sie nutzen?\n'
        '• Wenn du akut Hilfe, Rat oder einfach jemanden zum Reden brauchst\n'
        '• Um dich über deine Möglichkeiten und nächste Schritte zu informieren\n'
        '• Um an passende Stellen in deiner Nähe weitervermittelt zu werden\n\n'
        'Viele Nummern sind rund um die Uhr erreichbar. In akuter Gefahr '
        'wähle bitte immer den Notruf 110 oder 112.',
  );

  static const alleHilfestellen = (
    'Alle Hilfestellen',
    '/alle-hilfestellen',
    'Hier findest du alle Hilfestellen der App auf einen Blick – von '
        'Hilfetelefonen über Frauenhäuser bis zu psychischer und rechtlicher '
        'Unterstützung.\n\n'
        'Wofür kann ich sie nutzen?\n'
        '• Wenn du nicht genau weißt, welche Art von Hilfe du brauchst\n'
        '• Um gezielt nach einem Namen, Ort oder Thema zu suchen\n'
        '• Um Kontaktdaten wie Telefon, E-Mail oder Website schnell zu finden\n\n'
        'Viele Angebote sind kostenlos, vertraulich und auf Wunsch auch '
        'anonym. In akuter Gefahr wähle bitte immer den Notruf 110 oder 112.',
  );

  static const _entries = <(String, String, String)>[
    alleHilfestellen,
    hilfetelefon,
    (
      'Frauenhäuser',
      '/frauenhaeuser',
      'Frauenhäuser sind geschützte Einrichtungen, in denen Frauen (und ihre '
          'Kinder), die von Gewalt betroffen oder bedroht sind, vorübergehend '
          'sicher wohnen können. Die Adressen werden meist geheim gehalten.\n\n'
          'Wofür kann ich sie nutzen?\n'
          '• Als sicherer Zufluchtsort, wenn du zu Hause nicht sicher bist\n'
          '• Für Unterstützung und Beratung durch Fachkräfte\n'
          '• Für Hilfe bei Behördengängen, Finanzen, Wohnungssuche und rechtlichen Fragen\n\n'
          'Eine Aufnahme ist oft auch kurzfristig möglich – ruf am besten '
          'direkt an.',
    ),
    (
      'Psychische Unterstützung',
      '/psychische-unterstuetzung',
      'Psychische Unterstützung umfasst Angebote wie Krisendienste, '
          'psychologische Beratungsstellen, Seelsorge und Therapie.\n\n'
          'Wofür kann ich sie nutzen?\n'
          '• Wenn dich belastende Erlebnisse, Angst, Trauer oder Stress überfordern\n'
          '• Um Erlebtes zu verarbeiten und wieder Stabilität zu finden\n'
          '• In seelischen Krisen, auch kurzfristig und anonym\n\n'
          'Hilfe zu suchen ist kein Zeichen von Schwäche. Bei Gedanken, dir '
          'selbst etwas anzutun, wende dich bitte sofort an den Notruf 112.',
    ),
    (
      'Rechtliche Hilfe',
      '/rechtliche-hilfe',
      'Rechtliche Hilfe bekommst du bei Anwältinnen und Anwälten, '
          'Rechtsberatungsstellen und Opferhilfe-Organisationen.\n\n'
          'Wofür kann ich sie nutzen?\n'
          '• Um deine Rechte kennenzulernen, z. B. bei Gewalt, Trennung oder Sorgerecht\n'
          '• Für Fragen zu Anzeige, Schutzanordnungen oder Kontaktverboten\n'
          '• Für Begleitung und Vertretung in einem Gerichtsverfahren\n\n'
          'Wenn du wenig Geld hast, kannst du unter Umständen Beratungs- oder '
          'Prozesskostenhilfe erhalten.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Startmenü',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              for (final entry in _entries)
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
                  tooltip: 'Einstellungen',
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
