import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../language/l10n.dart';

/// Gründe, warum kein Standort vorliegt. Der Anzeigetext kommt aus den
/// Übersetzungen, siehe [locationProblemText].
enum LocationProblem { serviceDisabled, blocked, denied, unavailable }

/// Anzeigetext für ein [LocationProblem] in der gewählten Sprache.
String locationProblemText(AppLocalizations l, LocationProblem problem) =>
    switch (problem) {
      LocationProblem.serviceDisabled => l.locationProblemServiceDisabled,
      LocationProblem.blocked => l.locationProblemBlocked,
      LocationProblem.denied => l.locationProblemDenied,
      LocationProblem.unavailable => l.locationProblemUnavailable,
    };

/// Zentrale Standortverwaltung der App (Karte + Einstellungen).
///
/// Datenschutz:
/// * Der Standort wird nur nach Zustimmung abgefragt.
/// * Er bleibt im Arbeitsspeicher des Geräts: nicht gespeichert, nicht an das
///   YANA-Backend gesendet. Gespeichert wird nur die Entscheidung (ja/nein).
class LocationController extends ChangeNotifier {
  LocationController._();

  static final LocationController instance = LocationController._();

  static const _prefKey = 'standortfreigabe';

  bool _loaded = false;
  bool? _consent; // null = noch nie gefragt
  Position? _position;
  bool _busy = false;
  LocationProblem? _problem;
  bool _blockedInSystem = false;

  /// Wurde die Nutzerin schon gefragt?
  bool get hasDecided => _consent != null;

  /// Ist die Standortfreigabe in YANA eingeschaltet?
  bool get enabled => _consent == true;

  /// Letzter ermittelter Standort (null = keiner / ausgeschaltet).
  Position? get position => _position;

  bool get busy => _busy;

  /// Grund, warum kein Standort vorliegt (für die Anzeige).
  LocationProblem? get problem => _problem;

  /// true, wenn der Zugriff nur noch über die Geräteeinstellungen
  /// wieder erlaubt werden kann.
  bool get blockedInSystem => _blockedInSystem;

  /// Gespeicherte Entscheidung laden (mehrfacher Aufruf ist unschädlich).
  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      _consent = prefs.getBool(_prefKey);
    } catch (e) {
      // Speicher nicht verfügbar (z. B. Plugin nach Hot Reload noch nicht
      // geladen): ohne gespeicherte Entscheidung weitermachen.
      debugPrint('Standortfreigabe konnte nicht geladen werden: $e');
    }
    notifyListeners();
  }

  Future<void> _saveConsent(bool value) async {
    _consent = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, value);
    } catch (e) {
      // Entscheidung gilt dann nur bis zum Neustart der App.
      debugPrint('Standortfreigabe konnte nicht gespeichert werden: $e');
    }
  }

  /// Zustimmung erteilt: speichern und Standort abfragen (inkl. Systemabfrage).
  Future<bool> enable() async {
    await _saveConsent(true);
    return refresh();
  }

  /// Zustimmung verweigert bzw. in den Einstellungen ausgeschaltet.
  Future<void> disable() async {
    await _saveConsent(false);
    _position = null;
    _problem = null;
    notifyListeners();
  }

  /// Standort neu ermitteln. Nur bei eingeschalteter Freigabe.
  Future<bool> refresh() async {
    if (_consent != true || _busy) return _position != null;
    _busy = true;
    _problem = null;
    _blockedInSystem = false;
    notifyListeners();
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _position = null;
        _problem = LocationProblem.serviceDisabled;
        return false;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        // Ablehnung im Systemdialog = Ablehnung in YANA, damit nicht bei
        // jedem Öffnen der Karte erneut gefragt wird.
        _blockedInSystem = permission == LocationPermission.deniedForever;
        await _saveConsent(false);
        _position = null;
        _problem = _blockedInSystem
            ? LocationProblem.blocked
            : LocationProblem.denied;
        return false;
      }

      _position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return true;
    } catch (_) {
      _position = null;
      _problem = LocationProblem.unavailable;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Öffnet die App-Einstellungen des Geräts (Berechtigung wieder erlauben
  /// oder ganz entziehen).
  Future<void> openSystemSettings() => Geolocator.openAppSettings();

  /// Entfernung vom aktuellen Standort in Metern (null = kein Standort).
  double? distanceTo(double lat, double lng) {
    final p = _position;
    if (p == null) return null;
    return Geolocator.distanceBetween(p.latitude, p.longitude, lat, lng);
  }
}

/// „etwa 2 km entfernt“ – bewusst gerundet.
String formatDistance(AppLocalizations l, double meters) {
  if (meters < 1000) return l.distanceLessThan1km;
  return l.distanceAboutKm((meters / 1000).round());
}
