import 'package:flutter/material.dart';

import 'core/language/l10n.dart';
import 'features/help/logic/help_filter.dart';
import 'hilfestellen.dart';

/// Zeigt ausschließlich Hilfestellen mit der API-Kategorie "Frauenhaus".
class FrauenhausScreen extends StatelessWidget {
  const FrauenhausScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HelpFacilityScreen(
      title: context.l10n.categoryShelters,
      onlyCategory: HelpCategories.shelter,
      info: context.l10n.screenInfoShelters,
    );
  }
}
