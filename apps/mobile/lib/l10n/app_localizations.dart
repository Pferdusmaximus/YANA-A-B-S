import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('pl'),
    Locale('ru'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'Hilfe-App'**
  String get appTitle;

  /// No description provided for @settings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settings;

  /// No description provided for @menu.
  ///
  /// In de, this message translates to:
  /// **'Menü'**
  String get menu;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @call.
  ///
  /// In de, this message translates to:
  /// **'Anrufen'**
  String get call;

  /// No description provided for @details.
  ///
  /// In de, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @comingSoon.
  ///
  /// In de, this message translates to:
  /// **'folgt'**
  String get comingSoon;

  /// No description provided for @loadError.
  ///
  /// In de, this message translates to:
  /// **'Daten konnten nicht geladen werden.'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get retry;

  /// No description provided for @noEntries.
  ///
  /// In de, this message translates to:
  /// **'Keine Einträge vorhanden.'**
  String get noEntries;

  /// No description provided for @generalInfo.
  ///
  /// In de, this message translates to:
  /// **'Allgemeine Informationen'**
  String get generalInfo;

  /// No description provided for @navMap.
  ///
  /// In de, this message translates to:
  /// **'Kartenansicht'**
  String get navMap;

  /// No description provided for @navHome.
  ///
  /// In de, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHelpBot.
  ///
  /// In de, this message translates to:
  /// **'Hilfs-Bot'**
  String get navHelpBot;

  /// No description provided for @chatPlaceholder.
  ///
  /// In de, this message translates to:
  /// **'Hilfs-Bot mit Chat – separates Modul'**
  String get chatPlaceholder;

  /// No description provided for @emergency.
  ///
  /// In de, this message translates to:
  /// **'Notfall'**
  String get emergency;

  /// No description provided for @emergencyQuestion.
  ///
  /// In de, this message translates to:
  /// **'Welchen Notruf möchtest du wählen?'**
  String get emergencyQuestion;

  /// No description provided for @police110.
  ///
  /// In de, this message translates to:
  /// **'Polizei 110'**
  String get police110;

  /// No description provided for @ambulance112.
  ///
  /// In de, this message translates to:
  /// **'Notarzt 112'**
  String get ambulance112;

  /// No description provided for @quickCallViolenceAgainstWomen.
  ///
  /// In de, this message translates to:
  /// **'Hilfetelefon Gewalt gegen Frauen'**
  String get quickCallViolenceAgainstWomen;

  /// No description provided for @quickCallSexualAbuse.
  ///
  /// In de, this message translates to:
  /// **'Hilfetelefon Sexueller Missbrauch'**
  String get quickCallSexualAbuse;

  /// No description provided for @quickCallMen.
  ///
  /// In de, this message translates to:
  /// **'Männerhilfetelefon'**
  String get quickCallMen;

  /// No description provided for @startMenu.
  ///
  /// In de, this message translates to:
  /// **'Startmenü'**
  String get startMenu;

  /// No description provided for @categoryAll.
  ///
  /// In de, this message translates to:
  /// **'Alle Hilfestellen'**
  String get categoryAll;

  /// No description provided for @categoryHotline.
  ///
  /// In de, this message translates to:
  /// **'Hilfetelefon'**
  String get categoryHotline;

  /// No description provided for @categoryShelters.
  ///
  /// In de, this message translates to:
  /// **'Frauenhäuser'**
  String get categoryShelters;

  /// No description provided for @categoryMental.
  ///
  /// In de, this message translates to:
  /// **'Psychische Unterstützung'**
  String get categoryMental;

  /// No description provided for @categoryLegal.
  ///
  /// In de, this message translates to:
  /// **'Rechtliche Hilfe'**
  String get categoryLegal;

  /// No description provided for @infoAll.
  ///
  /// In de, this message translates to:
  /// **'Hier findest du alle Hilfestellen der App auf einen Blick – von Hilfetelefonen über Frauenhäuser bis zu psychischer und rechtlicher Unterstützung.\n\nWofür kann ich sie nutzen?\n• Wenn du nicht genau weißt, welche Art von Hilfe du brauchst\n• Um gezielt nach einem Namen, Ort oder Thema zu suchen\n• Um Kontaktdaten wie Telefon, E-Mail oder Website schnell zu finden\n\nViele Angebote sind kostenlos, vertraulich und auf Wunsch auch anonym. In akuter Gefahr wähle bitte immer den Notruf 110 oder 112.'**
  String get infoAll;

  /// No description provided for @infoHotline.
  ///
  /// In de, this message translates to:
  /// **'Hilfetelefone sind Telefonnummern, unter denen du schnell und meist kostenlos mit geschulten Beraterinnen und Beratern sprechen kannst.\n\nWofür kann ich sie nutzen?\n• Wenn du akut Hilfe, Rat oder einfach jemanden zum Reden brauchst\n• Um dich über deine Möglichkeiten und nächste Schritte zu informieren\n• Um an passende Stellen in deiner Nähe weitervermittelt zu werden\n\nViele Nummern sind rund um die Uhr erreichbar. In akuter Gefahr wähle bitte immer den Notruf 110 oder 112.'**
  String get infoHotline;

  /// No description provided for @infoShelters.
  ///
  /// In de, this message translates to:
  /// **'Frauenhäuser sind geschützte Einrichtungen, in denen Frauen (und ihre Kinder), die von Gewalt betroffen oder bedroht sind, vorübergehend sicher wohnen können. Die Adressen werden meist geheim gehalten.\n\nWofür kann ich sie nutzen?\n• Als sicherer Zufluchtsort, wenn du zu Hause nicht sicher bist\n• Für Unterstützung und Beratung durch Fachkräfte\n• Für Hilfe bei Behördengängen, Finanzen, Wohnungssuche und rechtlichen Fragen\n\nEine Aufnahme ist oft auch kurzfristig möglich – ruf am besten direkt an.'**
  String get infoShelters;

  /// No description provided for @infoMental.
  ///
  /// In de, this message translates to:
  /// **'Psychische Unterstützung umfasst Angebote wie Krisendienste, psychologische Beratungsstellen, Seelsorge und Therapie.\n\nWofür kann ich sie nutzen?\n• Wenn dich belastende Erlebnisse, Angst, Trauer oder Stress überfordern\n• Um Erlebtes zu verarbeiten und wieder Stabilität zu finden\n• In seelischen Krisen, auch kurzfristig und anonym\n\nHilfe zu suchen ist kein Zeichen von Schwäche. Bei Gedanken, dir selbst etwas anzutun, wende dich bitte sofort an den Notruf 112.'**
  String get infoMental;

  /// No description provided for @infoLegal.
  ///
  /// In de, this message translates to:
  /// **'Rechtliche Hilfe bekommst du bei Anwältinnen und Anwälten, Rechtsberatungsstellen und Opferhilfe-Organisationen.\n\nWofür kann ich sie nutzen?\n• Um deine Rechte kennenzulernen, z. B. bei Gewalt, Trennung oder Sorgerecht\n• Für Fragen zu Anzeige, Schutzanordnungen oder Kontaktverboten\n• Für Begleitung und Vertretung in einem Gerichtsverfahren\n\nWenn du wenig Geld hast, kannst du unter Umständen Beratungs- oder Prozesskostenhilfe erhalten.'**
  String get infoLegal;

  /// No description provided for @screenInfoShelters.
  ///
  /// In de, this message translates to:
  /// **'Frauenhäuser bieten Schutz und eine sichere Unterkunft für Frauen und ihre Kinder, wenn sie von Gewalt betroffen oder bedroht sind. Ruf möglichst vorher an, um freie Plätze und die Aufnahme zu klären.'**
  String get screenInfoShelters;

  /// No description provided for @screenInfoMental.
  ///
  /// In de, this message translates to:
  /// **'Hier findest du Anlaufstellen für psychische Belastungen, Krisen und seelische Unterstützung. Beratungsstellen können dir helfen, passende nächste Schritte zu finden.\n\nBei akuter Gefahr ruf bitte den Notruf 112.'**
  String get screenInfoMental;

  /// No description provided for @screenInfoLegal.
  ///
  /// In de, this message translates to:
  /// **'Beratungsstellen und Fachkräfte können dich über deine Rechte und mögliche Schutzmaßnahmen informieren. Je nach Situation ist auch eine kostenlose oder vergünstigte Beratung möglich.'**
  String get screenInfoLegal;

  /// No description provided for @helpFacilities.
  ///
  /// In de, this message translates to:
  /// **'Hilfestellen'**
  String get helpFacilities;

  /// No description provided for @phoneLabel.
  ///
  /// In de, this message translates to:
  /// **'Telefon: {phone}'**
  String phoneLabel(String phone);

  /// No description provided for @emailLabel.
  ///
  /// In de, this message translates to:
  /// **'E-Mail: {email}'**
  String emailLabel(String email);

  /// No description provided for @websiteLabel.
  ///
  /// In de, this message translates to:
  /// **'Website: {url}'**
  String websiteLabel(String url);

  /// No description provided for @writeEmail.
  ///
  /// In de, this message translates to:
  /// **'E-Mail schreiben'**
  String get writeEmail;

  /// No description provided for @openWebsite.
  ///
  /// In de, this message translates to:
  /// **'Website öffnen'**
  String get openWebsite;

  /// No description provided for @searchHint.
  ///
  /// In de, this message translates to:
  /// **'Suche nach Name, Ort oder Thema …'**
  String get searchHint;

  /// No description provided for @noMatchingFacility.
  ///
  /// In de, this message translates to:
  /// **'Keine passende Hilfestelle gefunden.'**
  String get noMatchingFacility;

  /// No description provided for @settingPrivacy.
  ///
  /// In de, this message translates to:
  /// **'Datenschutz'**
  String get settingPrivacy;

  /// No description provided for @settingAccessibility.
  ///
  /// In de, this message translates to:
  /// **'Barrierefreiheit'**
  String get settingAccessibility;

  /// No description provided for @settingLocation.
  ///
  /// In de, this message translates to:
  /// **'Standortfreigabe'**
  String get settingLocation;

  /// No description provided for @settingLanguage.
  ///
  /// In de, this message translates to:
  /// **'Systemsprache'**
  String get settingLanguage;

  /// No description provided for @settingDarkmode.
  ///
  /// In de, this message translates to:
  /// **'Darkmode'**
  String get settingDarkmode;

  /// No description provided for @settingAbout.
  ///
  /// In de, this message translates to:
  /// **'Über die App'**
  String get settingAbout;

  /// No description provided for @languageChoose.
  ///
  /// In de, this message translates to:
  /// **'Wähle die Sprache für YANA.'**
  String get languageChoose;

  /// No description provided for @languageSave.
  ///
  /// In de, this message translates to:
  /// **'Sprache speichern'**
  String get languageSave;

  /// No description provided for @languageSaving.
  ///
  /// In de, this message translates to:
  /// **'Speichert …'**
  String get languageSaving;

  /// No description provided for @languageSaved.
  ///
  /// In de, this message translates to:
  /// **'Sprache gespeichert'**
  String get languageSaved;

  /// No description provided for @locationDetermining.
  ///
  /// In de, this message translates to:
  /// **'Standort wird ermittelt …'**
  String get locationDetermining;

  /// No description provided for @locationInUse.
  ///
  /// In de, this message translates to:
  /// **'Standort wird verwendet'**
  String get locationInUse;

  /// No description provided for @locationOutsideGermany.
  ///
  /// In de, this message translates to:
  /// **'Dein Standort liegt außerhalb Deutschlands.'**
  String get locationOutsideGermany;

  /// No description provided for @locationMapStartsIn.
  ///
  /// In de, this message translates to:
  /// **'Die Karte startet in {state}.'**
  String locationMapStartsIn(String state);

  /// No description provided for @locationNone.
  ///
  /// In de, this message translates to:
  /// **'Kein Standort'**
  String get locationNone;

  /// No description provided for @locationNotUsed.
  ///
  /// In de, this message translates to:
  /// **'Standort wird nicht verwendet'**
  String get locationNotUsed;

  /// No description provided for @locationNotUsedText.
  ///
  /// In de, this message translates to:
  /// **'Die Karte zeigt ganz Deutschland ohne Entfernungsangaben.'**
  String get locationNotUsedText;

  /// No description provided for @locationUse.
  ///
  /// In de, this message translates to:
  /// **'Standort verwenden'**
  String get locationUse;

  /// No description provided for @locationUseSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Für dein Bundesland auf der Karte und die Entfernung zu Hilfestellen.'**
  String get locationUseSubtitle;

  /// No description provided for @locationRefresh.
  ///
  /// In de, this message translates to:
  /// **'Standort aktualisieren'**
  String get locationRefresh;

  /// No description provided for @locationWhatHappensTitle.
  ///
  /// In de, this message translates to:
  /// **'Was passiert mit meinem Standort?'**
  String get locationWhatHappensTitle;

  /// No description provided for @locationWhatHappensText.
  ///
  /// In de, this message translates to:
  /// **'Dein Standort wird nur auf deinem Gerät verwendet. YANA speichert ihn nicht und sendet ihn nicht an unseren Server. Gespeichert wird nur, ob du die Standortfreigabe eingeschaltet hast.'**
  String get locationWhatHappensText;

  /// No description provided for @locationSheltersText.
  ///
  /// In de, this message translates to:
  /// **'Frauenhäuser werden zum Schutz der Bewohnerinnen nur mit ihrer Stadt angezeigt. Deshalb gibt es bei ihnen keine Entfernungsangabe.'**
  String get locationSheltersText;

  /// No description provided for @locationSystemPermission.
  ///
  /// In de, this message translates to:
  /// **'Berechtigung in den Geräteeinstellungen'**
  String get locationSystemPermission;

  /// No description provided for @locationSystemPermissionHint.
  ///
  /// In de, this message translates to:
  /// **'Dort kannst du den Standortzugriff für YANA ganz entziehen oder wieder erlauben, falls du ihn früher abgelehnt hast.'**
  String get locationSystemPermissionHint;

  /// No description provided for @locationProblemServiceDisabled.
  ///
  /// In de, this message translates to:
  /// **'Die Ortungsdienste deines Geräts sind ausgeschaltet.'**
  String get locationProblemServiceDisabled;

  /// No description provided for @locationProblemBlocked.
  ///
  /// In de, this message translates to:
  /// **'Der Standortzugriff ist in den Geräteeinstellungen blockiert.'**
  String get locationProblemBlocked;

  /// No description provided for @locationProblemDenied.
  ///
  /// In de, this message translates to:
  /// **'Der Standortzugriff wurde abgelehnt.'**
  String get locationProblemDenied;

  /// No description provided for @locationProblemUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Dein Standort konnte gerade nicht ermittelt werden.'**
  String get locationProblemUnavailable;

  /// No description provided for @distanceLessThan1km.
  ///
  /// In de, this message translates to:
  /// **'weniger als 1 km entfernt'**
  String get distanceLessThan1km;

  /// No description provided for @distanceAboutKm.
  ///
  /// In de, this message translates to:
  /// **'etwa {km} km entfernt'**
  String distanceAboutKm(int km);

  /// No description provided for @mapGroupTitleIn.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Hilfestelle in {city}} other{{count} Hilfestellen in {city}}}'**
  String mapGroupTitleIn(int count, String city);

  /// No description provided for @mapGroupTitleHere.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Hilfestelle an dieser Stelle} other{{count} Hilfestellen an dieser Stelle}}'**
  String mapGroupTitleHere(int count);

  /// No description provided for @mapZoomIn.
  ///
  /// In de, this message translates to:
  /// **'Hineinzoomen'**
  String get mapZoomIn;

  /// No description provided for @mapSheltersApproxHint.
  ///
  /// In de, this message translates to:
  /// **'Frauenhäuser werden zum Schutz der Bewohnerinnen nur mit ihrer Stadt angezeigt, nicht mit genauer Adresse.'**
  String get mapSheltersApproxHint;

  /// No description provided for @mapAskLocationTitle.
  ///
  /// In de, this message translates to:
  /// **'Standort verwenden?'**
  String get mapAskLocationTitle;

  /// No description provided for @mapAskLocationText.
  ///
  /// In de, this message translates to:
  /// **'YANA kann deinen Standort nutzen, um dir dein Bundesland und die ungefähre Entfernung zu Hilfestellen anzuzeigen.\n\nDein Standort wird von YANA nicht gespeichert und nicht an unseren Server gesendet.\n\nDu kannst das jederzeit in den Einstellungen unter „Standortfreigabe“ ändern.'**
  String get mapAskLocationText;

  /// No description provided for @mapDontAllow.
  ///
  /// In de, this message translates to:
  /// **'Nicht erlauben'**
  String get mapDontAllow;

  /// No description provided for @mapAllow.
  ///
  /// In de, this message translates to:
  /// **'Erlauben'**
  String get mapAllow;

  /// No description provided for @mapMoreDetailsLater.
  ///
  /// In de, this message translates to:
  /// **'Weitere Details folgen mit der Datenanbindung.'**
  String get mapMoreDetailsLater;

  /// No description provided for @germany.
  ///
  /// In de, this message translates to:
  /// **'Deutschland'**
  String get germany;

  /// No description provided for @mapCategoryIn.
  ///
  /// In de, this message translates to:
  /// **'{category} in {region}'**
  String mapCategoryIn(String category, String region);

  /// No description provided for @mapShowAllGermany.
  ///
  /// In de, this message translates to:
  /// **'Ganz Deutschland anzeigen'**
  String get mapShowAllGermany;

  /// No description provided for @mapMyLocation.
  ///
  /// In de, this message translates to:
  /// **'Mein Standort'**
  String get mapMyLocation;

  /// No description provided for @mapTapState.
  ///
  /// In de, this message translates to:
  /// **'Tippe auf ein Bundesland, um Hilfestellen zu sehen.'**
  String get mapTapState;

  /// No description provided for @mapNoEntries.
  ///
  /// In de, this message translates to:
  /// **'Keine Einträge für „{category}“ in {region}.'**
  String mapNoEntries(String category, String region);

  /// No description provided for @mapYourLocation.
  ///
  /// In de, this message translates to:
  /// **'Dein Standort'**
  String get mapYourLocation;

  /// No description provided for @mapTapForList.
  ///
  /// In de, this message translates to:
  /// **'{label}. Antippen für die Liste.'**
  String mapTapForList(String label);

  /// No description provided for @mapChooseCategory.
  ///
  /// In de, this message translates to:
  /// **'Kategorie wählen'**
  String get mapChooseCategory;

  /// No description provided for @mapEnlarge.
  ///
  /// In de, this message translates to:
  /// **'Vergrößern'**
  String get mapEnlarge;

  /// No description provided for @mapShrink.
  ///
  /// In de, this message translates to:
  /// **'Verkleinern'**
  String get mapShrink;

  /// No description provided for @mapApproximateLocation.
  ///
  /// In de, this message translates to:
  /// **'ungefährer Standort'**
  String get mapApproximateLocation;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'pl', 'ru', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
