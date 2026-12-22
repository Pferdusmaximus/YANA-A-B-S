// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Help App';

  @override
  String get settings => 'Settings';

  @override
  String get menu => 'Menu';

  @override
  String get cancel => 'Cancel';

  @override
  String get call => 'Call';

  @override
  String get details => 'Details';

  @override
  String get comingSoon => 'coming soon';

  @override
  String get loadError => 'Data could not be loaded.';

  @override
  String get retry => 'Try again';

  @override
  String get noEntries => 'No entries available.';

  @override
  String get generalInfo => 'General information';

  @override
  String get navMap => 'Map view';

  @override
  String get navHome => 'Home';

  @override
  String get navHelpBot => 'Help bot';

  @override
  String get chatPlaceholder => 'Help bot with chat – separate module';

  @override
  String get emergency => 'Emergency';

  @override
  String get emergencyQuestion => 'Which emergency number do you want to call?';

  @override
  String get police110 => 'Police 110';

  @override
  String get ambulance112 => 'Ambulance 112';

  @override
  String get quickCallViolenceAgainstWomen => 'Helpline Violence against Women';

  @override
  String get quickCallSexualAbuse => 'Helpline Sexual Abuse';

  @override
  String get quickCallMen => 'Helpline for Men';

  @override
  String get startMenu => 'Start menu';

  @override
  String get categoryAll => 'All support services';

  @override
  String get categoryHotline => 'Helplines';

  @override
  String get categoryShelters => 'Women\'s shelters';

  @override
  String get categoryMental => 'Psychological support';

  @override
  String get categoryLegal => 'Legal help';

  @override
  String get infoAll =>
      'Here you can find all support services in the app at a glance – from helplines and women\'s shelters to psychological and legal support.\n\nWhat can I use them for?\n• If you are not sure what kind of help you need\n• To search for a specific name, place or topic\n• To quickly find contact details such as phone, email or website\n\nMany services are free, confidential and anonymous if you wish. If you are in immediate danger, always call the emergency number 110 or 112.';

  @override
  String get infoHotline =>
      'Helplines are phone numbers where you can quickly talk to trained counsellors, usually free of charge.\n\nWhat can I use them for?\n• If you urgently need help, advice or simply someone to talk to\n• To learn about your options and next steps\n• To be referred to suitable services near you\n\nMany numbers are available around the clock. If you are in immediate danger, always call the emergency number 110 or 112.';

  @override
  String get infoShelters =>
      'Women\'s shelters are protected facilities where women (and their children) who are affected or threatened by violence can live safely for a while. The addresses are usually kept secret.\n\nWhat can I use them for?\n• As a safe refuge if you are not safe at home\n• For support and counselling from professionals\n• For help with authorities, finances, finding a flat and legal questions\n\nAdmission is often possible at short notice – it is best to call directly.';

  @override
  String get infoMental =>
      'Psychological support includes services such as crisis services, counselling centres, pastoral care and therapy.\n\nWhat can I use them for?\n• If distressing experiences, fear, grief or stress overwhelm you\n• To process what you have experienced and regain stability\n• In emotional crises, also at short notice and anonymously\n\nSeeking help is not a sign of weakness. If you have thoughts of harming yourself, please call the emergency number 112 immediately.';

  @override
  String get infoLegal =>
      'You can get legal help from lawyers, legal advice centres and victim support organisations.\n\nWhat can I use them for?\n• To learn about your rights, e.g. regarding violence, separation or custody\n• For questions about reporting a crime, protection orders or contact bans\n• For support and representation in court proceedings\n\nIf you have little money, you may be able to get legal advice aid or legal aid for court costs.';

  @override
  String get screenInfoShelters =>
      'Women\'s shelters offer protection and safe accommodation for women and their children who are affected or threatened by violence. If possible, call ahead to ask about free places and admission.';

  @override
  String get screenInfoMental =>
      'Here you can find places to turn to for psychological stress, crises and emotional support. Counselling centres can help you find the right next steps.\n\nIf you are in immediate danger, please call the emergency number 112.';

  @override
  String get screenInfoLegal =>
      'Counselling centres and professionals can inform you about your rights and possible protective measures. Depending on your situation, free or reduced-cost advice may also be available.';

  @override
  String get helpFacilities => 'Support services';

  @override
  String phoneLabel(String phone) {
    return 'Phone: $phone';
  }

  @override
  String emailLabel(String email) {
    return 'Email: $email';
  }

  @override
  String websiteLabel(String url) {
    return 'Website: $url';
  }

  @override
  String get writeEmail => 'Write an email';

  @override
  String get openWebsite => 'Open website';

  @override
  String get searchHint => 'Search by name, place or topic …';

  @override
  String get noMatchingFacility => 'No matching support service found.';

  @override
  String get settingPrivacy => 'Privacy';

  @override
  String get settingAccessibility => 'Accessibility';

  @override
  String get settingLocation => 'Location sharing';

  @override
  String get settingLanguage => 'Language';

  @override
  String get settingDarkmode => 'Dark mode';

  @override
  String get settingAbout => 'About the app';

  @override
  String get languageChoose => 'Choose the language for YANA.';

  @override
  String get languageSave => 'Save language';

  @override
  String get languageSaving => 'Saving …';

  @override
  String get languageSaved => 'Language saved';

  @override
  String get locationDetermining => 'Determining location …';

  @override
  String get locationInUse => 'Location is being used';

  @override
  String get locationOutsideGermany => 'Your location is outside Germany.';

  @override
  String locationMapStartsIn(String state) {
    return 'The map starts in $state.';
  }

  @override
  String get locationNone => 'No location';

  @override
  String get locationNotUsed => 'Location is not being used';

  @override
  String get locationNotUsedText =>
      'The map shows all of Germany without distances.';

  @override
  String get locationUse => 'Use location';

  @override
  String get locationUseSubtitle =>
      'For your federal state on the map and the distance to support services.';

  @override
  String get locationRefresh => 'Update location';

  @override
  String get locationWhatHappensTitle => 'What happens to my location?';

  @override
  String get locationWhatHappensText =>
      'Your location is only used on your device. YANA does not store it and does not send it to our server. The only thing stored is whether you have turned on location sharing.';

  @override
  String get locationSheltersText =>
      'To protect the residents, women\'s shelters are only shown with their city. That is why no distance is shown for them.';

  @override
  String get locationSystemPermission => 'Permission in device settings';

  @override
  String get locationSystemPermissionHint =>
      'There you can completely revoke YANA\'s location access or allow it again if you declined it earlier.';

  @override
  String get locationProblemServiceDisabled =>
      'Your device\'s location services are turned off.';

  @override
  String get locationProblemBlocked =>
      'Location access is blocked in the device settings.';

  @override
  String get locationProblemDenied => 'Location access was denied.';

  @override
  String get locationProblemUnavailable =>
      'Your location could not be determined right now.';

  @override
  String get distanceLessThan1km => 'less than 1 km away';

  @override
  String distanceAboutKm(int km) {
    return 'about $km km away';
  }

  @override
  String mapGroupTitleIn(int count, String city) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count support services in $city',
      one: '1 support service in $city',
    );
    return '$_temp0';
  }

  @override
  String mapGroupTitleHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count support services at this spot',
      one: '1 support service at this spot',
    );
    return '$_temp0';
  }

  @override
  String get mapZoomIn => 'Zoom in';

  @override
  String get mapSheltersApproxHint =>
      'To protect the residents, women\'s shelters are only shown with their city, not with an exact address.';

  @override
  String get mapAskLocationTitle => 'Use location?';

  @override
  String get mapAskLocationText =>
      'YANA can use your location to show you your federal state and the approximate distance to support services.\n\nYANA does not store your location and does not send it to our server.\n\nYou can change this at any time in the settings under “Location sharing”.';

  @override
  String get mapDontAllow => 'Don\'t allow';

  @override
  String get mapAllow => 'Allow';

  @override
  String get mapMoreDetailsLater =>
      'More details will follow once the data is connected.';

  @override
  String get germany => 'Germany';

  @override
  String mapCategoryIn(String category, String region) {
    return '$category in $region';
  }

  @override
  String get mapShowAllGermany => 'Show all of Germany';

  @override
  String get mapMyLocation => 'My location';

  @override
  String get mapTapState => 'Tap a federal state to see support services.';

  @override
  String mapNoEntries(String category, String region) {
    return 'No entries for “$category” in $region.';
  }

  @override
  String get mapYourLocation => 'Your location';

  @override
  String mapTapForList(String label) {
    return '$label. Tap for the list.';
  }

  @override
  String get mapChooseCategory => 'Choose category';

  @override
  String get mapEnlarge => 'Zoom in';

  @override
  String get mapShrink => 'Zoom out';

  @override
  String get mapApproximateLocation => 'approximate location';
}
