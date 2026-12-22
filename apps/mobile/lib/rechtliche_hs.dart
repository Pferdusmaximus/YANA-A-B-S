import 'package:flutter/material.dart';

import 'core/language/l10n.dart';
import 'features/help/logic/help_filter.dart';
import 'hilfestellen.dart';

/// Zeigt ausschließlich Hilfestellen mit der Kategorie "Rechtliche Hilfe".
class RechtlicheHilfeScreen extends StatelessWidget {
  const RechtlicheHilfeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HelpFacilityScreen(
      title: context.l10n.categoryLegal,
      onlyCategory: HelpCategories.legal,
      info: context.l10n.screenInfoLegal,
    );
  }
}
