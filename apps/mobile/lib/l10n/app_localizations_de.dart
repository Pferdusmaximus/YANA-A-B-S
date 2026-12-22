// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Hilfe-App';

  @override
  String get settings => 'Einstellungen';

  @override
  String get menu => 'Menü';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get call => 'Anrufen';

  @override
  String get details => 'Details';

  @override
  String get comingSoon => 'folgt';

  @override
  String get loadError => 'Daten konnten nicht geladen werden.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get noEntries => 'Keine Einträge vorhanden.';

  @override
  String get generalInfo => 'Allgemeine Informationen';

  @override
  String get navMap => 'Kartenansicht';

  @override
  String get navHome => 'Home';

  @override
  String get navHelpBot => 'Hilfs-Bot';

  @override
  String get chatPlaceholder => 'Hilfs-Bot mit Chat – separates Modul';

  @override
  String get emergency => 'Notfall';

  @override
  String get emergencyQuestion => 'Welchen Notruf möchtest du wählen?';

  @override
  String get police110 => 'Polizei 110';

  @override
  String get ambulance112 => 'Notarzt 112';

  @override
  String get quickCallViolenceAgainstWomen =>
      'Hilfetelefon Gewalt gegen Frauen';

  @override
  String get quickCallSexualAbuse => 'Hilfetelefon Sexueller Missbrauch';

  @override
  String get quickCallMen => 'Männerhilfetelefon';

  @override
  String get startMenu => 'Startmenü';

  @override
  String get categoryAll => 'Alle Hilfestellen';

  @override
  String get categoryHotline => 'Hilfetelefon';

  @override
  String get categoryShelters => 'Frauenhäuser';

  @override
  String get categoryMental => 'Psychische Unterstützung';

  @override
  String get categoryLegal => 'Rechtliche Hilfe';

  @override
  String get infoAll =>
      'Hier findest du alle Hilfestellen der App auf einen Blick – von Hilfetelefonen über Frauenhäuser bis zu psychischer und rechtlicher Unterstützung.\n\nWofür kann ich sie nutzen?\n• Wenn du nicht genau weißt, welche Art von Hilfe du brauchst\n• Um gezielt nach einem Namen, Ort oder Thema zu suchen\n• Um Kontaktdaten wie Telefon, E-Mail oder Website schnell zu finden\n\nViele Angebote sind kostenlos, vertraulich und auf Wunsch auch anonym. In akuter Gefahr wähle bitte immer den Notruf 110 oder 112.';

  @override
  String get infoHotline =>
      'Hilfetelefone sind Telefonnummern, unter denen du schnell und meist kostenlos mit geschulten Beraterinnen und Beratern sprechen kannst.\n\nWofür kann ich sie nutzen?\n• Wenn du akut Hilfe, Rat oder einfach jemanden zum Reden brauchst\n• Um dich über deine Möglichkeiten und nächste Schritte zu informieren\n• Um an passende Stellen in deiner Nähe weitervermittelt zu werden\n\nViele Nummern sind rund um die Uhr erreichbar. In akuter Gefahr wähle bitte immer den Notruf 110 oder 112.';

  @override
  String get infoShelters =>
      'Frauenhäuser sind geschützte Einrichtungen, in denen Frauen (und ihre Kinder), die von Gewalt betroffen oder bedroht sind, vorübergehend sicher wohnen können. Die Adressen werden meist geheim gehalten.\n\nWofür kann ich sie nutzen?\n• Als sicherer Zufluchtsort, wenn du zu Hause nicht sicher bist\n• Für Unterstützung und Beratung durch Fachkräfte\n• Für Hilfe bei Behördengängen, Finanzen, Wohnungssuche und rechtlichen Fragen\n\nEine Aufnahme ist oft auch kurzfristig möglich – ruf am besten direkt an.';

  @override
  String get infoMental =>
      'Psychische Unterstützung umfasst Angebote wie Krisendienste, psychologische Beratungsstellen, Seelsorge und Therapie.\n\nWofür kann ich sie nutzen?\n• Wenn dich belastende Erlebnisse, Angst, Trauer oder Stress überfordern\n• Um Erlebtes zu verarbeiten und wieder Stabilität zu finden\n• In seelischen Krisen, auch kurzfristig und anonym\n\nHilfe zu suchen ist kein Zeichen von Schwäche. Bei Gedanken, dir selbst etwas anzutun, wende dich bitte sofort an den Notruf 112.';

  @override
  String get infoLegal =>
      'Rechtliche Hilfe bekommst du bei Anwältinnen und Anwälten, Rechtsberatungsstellen und Opferhilfe-Organisationen.\n\nWofür kann ich sie nutzen?\n• Um deine Rechte kennenzulernen, z. B. bei Gewalt, Trennung oder Sorgerecht\n• Für Fragen zu Anzeige, Schutzanordnungen oder Kontaktverboten\n• Für Begleitung und Vertretung in einem Gerichtsverfahren\n\nWenn du wenig Geld hast, kannst du unter Umständen Beratungs- oder Prozesskostenhilfe erhalten.';

  @override
  String get screenInfoShelters =>
      'Frauenhäuser bieten Schutz und eine sichere Unterkunft für Frauen und ihre Kinder, wenn sie von Gewalt betroffen oder bedroht sind. Ruf möglichst vorher an, um freie Plätze und die Aufnahme zu klären.';

  @override
  String get screenInfoMental =>
      'Hier findest du Anlaufstellen für psychische Belastungen, Krisen und seelische Unterstützung. Beratungsstellen können dir helfen, passende nächste Schritte zu finden.\n\nBei akuter Gefahr ruf bitte den Notruf 112.';

  @override
  String get screenInfoLegal =>
      'Beratungsstellen und Fachkräfte können dich über deine Rechte und mögliche Schutzmaßnahmen informieren. Je nach Situation ist auch eine kostenlose oder vergünstigte Beratung möglich.';

  @override
  String get helpFacilities => 'Hilfestellen';

  @override
  String phoneLabel(String phone) {
    return 'Telefon: $phone';
  }

  @override
  String emailLabel(String email) {
    return 'E-Mail: $email';
  }

  @override
  String websiteLabel(String url) {
    return 'Website: $url';
  }

  @override
  String get writeEmail => 'E-Mail schreiben';

  @override
  String get openWebsite => 'Website öffnen';

  @override
  String get searchHint => 'Suche nach Name, Ort oder Thema …';

  @override
  String get noMatchingFacility => 'Keine passende Hilfestelle gefunden.';

  @override
  String get settingPrivacy => 'Datenschutz';

  @override
  String get settingAccessibility => 'Barrierefreiheit';

  @override
  String get settingLocation => 'Standortfreigabe';

  @override
  String get settingLanguage => 'Systemsprache';

  @override
  String get settingDarkmode => 'Darkmode';

  @override
  String get settingAbout => 'Über die App';

  @override
  String get languageChoose => 'Wähle die Sprache für YANA.';

  @override
  String get languageSave => 'Sprache speichern';

  @override
  String get languageSaving => 'Speichert …';

  @override
  String get languageSaved => 'Sprache gespeichert';

  @override
  String get locationDetermining => 'Standort wird ermittelt …';

  @override
  String get locationInUse => 'Standort wird verwendet';

  @override
  String get locationOutsideGermany =>
      'Dein Standort liegt außerhalb Deutschlands.';

  @override
  String locationMapStartsIn(String state) {
    return 'Die Karte startet in $state.';
  }

  @override
  String get locationNone => 'Kein Standort';

  @override
  String get locationNotUsed => 'Standort wird nicht verwendet';

  @override
  String get locationNotUsedText =>
      'Die Karte zeigt ganz Deutschland ohne Entfernungsangaben.';

  @override
  String get locationUse => 'Standort verwenden';

  @override
  String get locationUseSubtitle =>
      'Für dein Bundesland auf der Karte und die Entfernung zu Hilfestellen.';

  @override
  String get locationRefresh => 'Standort aktualisieren';

  @override
  String get locationWhatHappensTitle => 'Was passiert mit meinem Standort?';

  @override
  String get locationWhatHappensText =>
      'Dein Standort wird nur auf deinem Gerät verwendet. YANA speichert ihn nicht und sendet ihn nicht an unseren Server. Gespeichert wird nur, ob du die Standortfreigabe eingeschaltet hast.';

  @override
  String get locationSheltersText =>
      'Frauenhäuser werden zum Schutz der Bewohnerinnen nur mit ihrer Stadt angezeigt. Deshalb gibt es bei ihnen keine Entfernungsangabe.';

  @override
  String get locationSystemPermission =>
      'Berechtigung in den Geräteeinstellungen';

  @override
  String get locationSystemPermissionHint =>
      'Dort kannst du den Standortzugriff für YANA ganz entziehen oder wieder erlauben, falls du ihn früher abgelehnt hast.';

  @override
  String get locationProblemServiceDisabled =>
      'Die Ortungsdienste deines Geräts sind ausgeschaltet.';

  @override
  String get locationProblemBlocked =>
      'Der Standortzugriff ist in den Geräteeinstellungen blockiert.';

  @override
  String get locationProblemDenied => 'Der Standortzugriff wurde abgelehnt.';

  @override
  String get locationProblemUnavailable =>
      'Dein Standort konnte gerade nicht ermittelt werden.';

  @override
  String get distanceLessThan1km => 'weniger als 1 km entfernt';

  @override
  String distanceAboutKm(int km) {
    return 'etwa $km km entfernt';
  }

  @override
  String mapGroupTitleIn(int count, String city) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hilfestellen in $city',
      one: '1 Hilfestelle in $city',
    );
    return '$_temp0';
  }

  @override
  String mapGroupTitleHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hilfestellen an dieser Stelle',
      one: '1 Hilfestelle an dieser Stelle',
    );
    return '$_temp0';
  }

  @override
  String get mapZoomIn => 'Hineinzoomen';

  @override
  String get mapSheltersApproxHint =>
      'Frauenhäuser werden zum Schutz der Bewohnerinnen nur mit ihrer Stadt angezeigt, nicht mit genauer Adresse.';

  @override
  String get mapAskLocationTitle => 'Standort verwenden?';

  @override
  String get mapAskLocationText =>
      'YANA kann deinen Standort nutzen, um dir dein Bundesland und die ungefähre Entfernung zu Hilfestellen anzuzeigen.\n\nDein Standort wird von YANA nicht gespeichert und nicht an unseren Server gesendet.\n\nDu kannst das jederzeit in den Einstellungen unter „Standortfreigabe“ ändern.';

  @override
  String get mapDontAllow => 'Nicht erlauben';

  @override
  String get mapAllow => 'Erlauben';

  @override
  String get mapMoreDetailsLater =>
      'Weitere Details folgen mit der Datenanbindung.';

  @override
  String get germany => 'Deutschland';

  @override
  String mapCategoryIn(String category, String region) {
    return '$category in $region';
  }

  @override
  String get mapShowAllGermany => 'Ganz Deutschland anzeigen';

  @override
  String get mapMyLocation => 'Mein Standort';

  @override
  String get mapTapState =>
      'Tippe auf ein Bundesland, um Hilfestellen zu sehen.';

  @override
  String mapNoEntries(String category, String region) {
    return 'Keine Einträge für „$category“ in $region.';
  }

  @override
  String get mapYourLocation => 'Dein Standort';

  @override
  String mapTapForList(String label) {
    return '$label. Antippen für die Liste.';
  }

  @override
  String get mapChooseCategory => 'Kategorie wählen';

  @override
  String get mapEnlarge => 'Vergrößern';

  @override
  String get mapShrink => 'Verkleinern';

  @override
  String get mapApproximateLocation => 'ungefährer Standort';
}
