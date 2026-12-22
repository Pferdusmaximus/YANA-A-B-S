import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

export '../../l10n/app_localizations.dart';

/// Kurzschreibweise für die übersetzten Texte: `context.l10n.settings`.
///
/// Die Texte selbst stehen in `lib/l10n/app_<sprache>.arb`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
