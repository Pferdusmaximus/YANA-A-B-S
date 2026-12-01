import 'package:flutter/material.dart';

import 'features/help/logic/help_filter.dart';
import 'hilfestellen.dart';

/// Zeigt ausschließlich Hilfestellen mit der Kategorie "Psychische Hilfe".
class PsychischeHilfeScreen extends StatelessWidget {
  const PsychischeHilfeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const HelpFacilityScreen(
      title: 'Psychische Unterstützung',
      onlyCategory: HelpCategories.mentalHealth,
      info: 'Hier findest du Anlaufstellen für psychische Belastungen, '
          'Krisen und seelische Unterstützung. Beratungsstellen können '
          'dir helfen, passende nächste Schritte zu finden.\n\n'
          'Bei akuter Gefahr ruf bitte den Notruf 112.',
    );
  }
}
