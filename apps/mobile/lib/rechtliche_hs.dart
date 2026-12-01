import 'package:flutter/material.dart';

import 'features/help/logic/help_filter.dart';
import 'hilfestellen.dart';

/// Zeigt ausschließlich Hilfestellen mit der Kategorie "Rechtliche Hilfe".
class RechtlicheHilfeScreen extends StatelessWidget {
  const RechtlicheHilfeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const HelpFacilityScreen(
      title: 'Rechtliche Hilfe',
      onlyCategory: HelpCategories.legal,
      info: 'Beratungsstellen und Fachkräfte können dich über deine '
          'Rechte und mögliche Schutzmaßnahmen informieren. Je nach '
          'Situation ist auch eine kostenlose oder vergünstigte '
          'Beratung möglich.',
    );
  }
}
