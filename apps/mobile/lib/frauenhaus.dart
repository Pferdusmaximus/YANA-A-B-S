import 'package:flutter/material.dart';

import 'features/help/logic/help_filter.dart';
import 'hilfestellen.dart';

/// Zeigt ausschließlich Hilfestellen mit der API-Kategorie "Frauenhaus".
class FrauenhausScreen extends StatelessWidget {
  const FrauenhausScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const HelpFacilityScreen(
      title: 'Frauenhäuser',
      onlyCategory: HelpCategories.shelter,
      info: 'Frauenhäuser bieten Schutz und eine sichere Unterkunft für '
          'Frauen und ihre Kinder, wenn sie von Gewalt betroffen oder '
          'bedroht sind. Ruf möglichst vorher an, um freie Plätze und '
          'die Aufnahme zu klären.',
    );
  }
}
