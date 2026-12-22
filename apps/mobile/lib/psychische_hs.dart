import 'package:flutter/material.dart';

import 'core/language/l10n.dart';
import 'features/help/logic/help_filter.dart';
import 'hilfestellen.dart';

/// Zeigt ausschließlich Hilfestellen mit der Kategorie "Psychische Hilfe".
class PsychischeHilfeScreen extends StatelessWidget {
  const PsychischeHilfeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HelpFacilityScreen(
      title: context.l10n.categoryMental,
      onlyCategory: HelpCategories.mentalHealth,
      info: context.l10n.screenInfoMental,
    );
  }
}
