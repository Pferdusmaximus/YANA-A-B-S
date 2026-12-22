import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../core/language/l10n.dart';
import '../../core/location/location_controller.dart';

part 'germany_states.dart';

// ---------------------------------------------------------------------------
// Kartenansicht (nur UI) – laut Mock-up Seite 4.
//
// Die Karte zeigt alle Bundesländer. Ein Klick/Tipp auf ein Bundesland wählt
// es aus und zoomt hinein. Mit der Maus (oder dem Finger) lässt sich die
// Karte verschieben, mit dem Mausrad bzw. zwei Fingern zoomen.
//
// Die echte Datenanbindung folgt separat. Dafür genügt es,
//   * die Liste `facilities` aus dem Backend zu befüllen (mit lat/lng und
//     Bundesland-ID wie 'DE-BY'),
//   * `onDetails` und ggf. `onRegionChanged` zu übergeben.
//
// Standort: siehe LocationController. Beim ersten Öffnen der Karte fragt die
// App (eigener Hinweis + Systemabfrage), ob der Standort genutzt werden darf.
// * Zustimmung: Start im eigenen Bundesland, eigener Standort als Punkt,
//   Entfernung „etwa X km entfernt“ (nicht bei Einträgen mit nur ungefährer
//   Lage, z. B. Frauenhäusern).
// * Ablehnung: ganz Deutschland ohne ausgewähltes Bundesland.
// ---------------------------------------------------------------------------

/// Kategorien des Auswahlfelds oben (identisch zum Startmenü).
/// Das sind interne Schlüssel (passend zu [MapFacility.category]) – angezeigt
/// wird immer [mapCategoryLabel] in der gewählten Sprache.
const List<String> kMapCategories = [
  'Alle Hilfestellen',
  'Hilfetelefon',
  'Frauenhäuser',
  'Psychische Unterstützung',
  'Rechtliche Hilfe',
];

/// Übersetzter Anzeigename einer Kategorie aus [kMapCategories].
String mapCategoryLabel(AppLocalizations l, String category) =>
    switch (category) {
      'Alle Hilfestellen' => l.categoryAll,
      'Hilfetelefon' => l.categoryHotline,
      'Frauenhäuser' => l.categoryShelters,
      'Psychische Unterstützung' => l.categoryMental,
      'Rechtliche Hilfe' => l.categoryLegal,
      _ => category,
    };

/// Rechnet Breiten-/Längengrad in Koordinaten der Kartenzeichnung um.
Offset geoToMap(double lat, double lng) => Offset(
      (lng - _kLon0) * _kCosLat * _kScale,
      (_kLat0 - lat) * _kScale,
    );

/// Ein Eintrag auf der Karte.
class MapFacility {
  const MapFacility({
    required this.id,
    required this.name,
    required this.city,
    required this.category,
    required this.stateId,
    required this.lat,
    required this.lng,
    this.distance,
    this.approximate = false,
  });

  final String id;
  final String name;
  final String city;

  /// Einer der Werte aus [kMapCategories] (außer „Alle Hilfestellen“).
  final String category;

  /// Bundesland nach ISO 3166-2, z. B. 'DE-BY' oder 'DE-HE'.
  final String stateId;

  final double lat;
  final double lng;

  /// z. B. „2,4 km“ – kommt später aus der Standortberechnung.
  final String? distance;

  /// true = nur ungefähre Lage (z. B. Frauenhäuser: Marker im Stadtmittelpunkt,
  /// weil die genaue Adresse geheim bleibt).
  final bool approximate;

  Offset get mapPosition => geoToMap(lat, lng);
}

/// Demo-Daten nur für die Darstellung.
/// Frauenhäuser liegen – wie später mit echten Daten – im Stadtmittelpunkt,
/// mehrere in derselben Stadt also genau übereinander.
const List<MapFacility> demoFacilities = [
  // Bayern
  MapFacility(id: '1', name: '[NAME DER HILFESTELLE]', city: 'München', category: 'Frauenhäuser', stateId: 'DE-BY', lat: 48.137, lng: 11.575, approximate: true),
  MapFacility(id: '2', name: 'Beispiel-Frauenhaus München 2', city: 'München', category: 'Frauenhäuser', stateId: 'DE-BY', lat: 48.137, lng: 11.575, approximate: true),
  MapFacility(id: '3', name: 'Beispiel-Frauenhaus München 3', city: 'München', category: 'Frauenhäuser', stateId: 'DE-BY', lat: 48.137, lng: 11.575, approximate: true),
  MapFacility(id: '4', name: 'Beispiel-Frauenhaus München 4', city: 'München', category: 'Frauenhäuser', stateId: 'DE-BY', lat: 48.137, lng: 11.575, approximate: true),
  MapFacility(id: '5', name: 'Beispiel-Frauenhaus Würzburg', city: 'Würzburg', category: 'Frauenhäuser', stateId: 'DE-BY', lat: 49.79, lng: 9.95, approximate: true),
  MapFacility(id: '6', name: 'Beispiel-Frauenhaus Nürnberg', city: 'Nürnberg', category: 'Frauenhäuser', stateId: 'DE-BY', lat: 49.45, lng: 11.08, approximate: true),
  MapFacility(id: '7', name: 'Beispiel-Frauenhaus Nürnberg 2', city: 'Nürnberg', category: 'Frauenhäuser', stateId: 'DE-BY', lat: 49.45, lng: 11.08, approximate: true),
  MapFacility(id: '8', name: 'Beispiel-Frauenhaus Regensburg', city: 'Regensburg', category: 'Frauenhäuser', stateId: 'DE-BY', lat: 49.01, lng: 12.10, approximate: true),
  MapFacility(id: '9', name: 'Beispiel-Frauenhaus Augsburg', city: 'Augsburg', category: 'Frauenhäuser', stateId: 'DE-BY', lat: 48.37, lng: 10.90, approximate: true),
  MapFacility(id: '10', name: 'Beispiel-Frauenhaus Passau', city: 'Passau', category: 'Frauenhäuser', stateId: 'DE-BY', lat: 48.57, lng: 13.43, approximate: true),
  MapFacility(id: '11', name: 'Beispiel-Kanzlei Augsburg', city: 'Augsburg', category: 'Rechtliche Hilfe', stateId: 'DE-BY', lat: 48.362, lng: 10.885),
  MapFacility(id: '12', name: 'Beispiel-Beratungsstelle München', city: 'München', category: 'Psychische Unterstützung', stateId: 'DE-BY', lat: 48.15, lng: 11.55),
  // Hessen
  MapFacility(id: '20', name: 'Beispiel-Frauenhaus Frankfurt 1', city: 'Frankfurt am Main', category: 'Frauenhäuser', stateId: 'DE-HE', lat: 50.11, lng: 8.68, approximate: true),
  MapFacility(id: '21', name: 'Beispiel-Frauenhaus Frankfurt 2', city: 'Frankfurt am Main', category: 'Frauenhäuser', stateId: 'DE-HE', lat: 50.11, lng: 8.68, approximate: true),
  MapFacility(id: '22', name: 'Beispiel-Frauenhaus Frankfurt 3', city: 'Frankfurt am Main', category: 'Frauenhäuser', stateId: 'DE-HE', lat: 50.11, lng: 8.68, approximate: true),
  MapFacility(id: '23', name: 'Beispiel-Frauenhaus Kassel', city: 'Kassel', category: 'Frauenhäuser', stateId: 'DE-HE', lat: 51.31, lng: 9.48, approximate: true),
  MapFacility(id: '24', name: 'Beispiel-Frauenhaus Wiesbaden', city: 'Wiesbaden', category: 'Frauenhäuser', stateId: 'DE-HE', lat: 50.08, lng: 8.24, approximate: true),
  MapFacility(id: '25', name: 'Beispiel-Frauenhaus Gießen', city: 'Gießen', category: 'Frauenhäuser', stateId: 'DE-HE', lat: 50.58, lng: 8.68, approximate: true),
  MapFacility(id: '26', name: 'Beispiel-Kanzlei Darmstadt', city: 'Darmstadt', category: 'Rechtliche Hilfe', stateId: 'DE-HE', lat: 49.87, lng: 8.65),
  // Weitere Bundesländer
  MapFacility(id: '30', name: 'Beispiel-Frauenhaus Stuttgart', city: 'Stuttgart', category: 'Frauenhäuser', stateId: 'DE-BW', lat: 48.78, lng: 9.18, approximate: true),
  MapFacility(id: '31', name: 'Beispiel-Frauenhaus Erfurt', city: 'Erfurt', category: 'Frauenhäuser', stateId: 'DE-TH', lat: 50.98, lng: 11.03, approximate: true),
  MapFacility(id: '32', name: 'Beispiel-Frauenhaus Leipzig', city: 'Leipzig', category: 'Frauenhäuser', stateId: 'DE-SN', lat: 51.34, lng: 12.37, approximate: true),
  MapFacility(id: '33', name: 'Beispiel-Frauenhaus Köln', city: 'Köln', category: 'Frauenhäuser', stateId: 'DE-NW', lat: 50.94, lng: 6.96, approximate: true),
  MapFacility(id: '34', name: 'Beispiel-Frauenhaus Berlin', city: 'Berlin', category: 'Frauenhäuser', stateId: 'DE-BE', lat: 52.52, lng: 13.40, approximate: true),
  MapFacility(id: '35', name: 'Beispiel-Frauenhaus Hamburg', city: 'Hamburg', category: 'Frauenhäuser', stateId: 'DE-HH', lat: 53.55, lng: 10.00, approximate: true),
];

// ---------------------------------------------------------------------------
// Bundesländer (Formdaten stehen in germany_states.dart)
// ---------------------------------------------------------------------------
class _StateShape {
  const _StateShape({
    required this.id,
    required this.name,
    required this.label,
    required this.rings,
  });

  final String id;
  final String name;
  final Offset label;

  /// Jeder Ring: x1, y1, x2, y2, …
  final List<List<double>> rings;
}

final Map<String, Path> _statePaths = {
  for (final s in _germanStates) s.id: _buildPath(s),
};

Path _buildPath(_StateShape s) {
  final path = Path()..fillType = PathFillType.evenOdd;
  for (final r in s.rings) {
    path.moveTo(r[0], r[1]);
    for (var i = 2; i + 1 < r.length; i += 2) {
      path.lineTo(r[i], r[i + 1]);
    }
    path.close();
  }
  return path;
}

/// Bundesland zu einer Koordinate, z. B. 'DE-HE' (null = außerhalb).
String? stateIdAt(double lat, double lng) => _stateAt(geoToMap(lat, lng));

/// Name eines Bundeslands, z. B. 'DE-HE' -> 'Hessen'.
String stateName(String id) => _stateById(id).name;

_StateShape _stateById(String id) =>
    _germanStates.firstWhere((s) => s.id == id, orElse: () => _germanStates[1]);

/// Bundesland an einem Punkt der Karte (kleinstes zuerst, damit Berlin vor
/// Brandenburg und Bremen vor Niedersachsen gewinnt).
String? _stateAt(Offset point) {
  String? hit;
  double hitArea = double.infinity;
  for (final s in _germanStates) {
    final path = _statePaths[s.id]!;
    if (!path.contains(point)) continue;
    final b = path.getBounds();
    final area = b.width * b.height;
    if (area < hitArea) {
      hit = s.id;
      hitArea = area;
    }
  }
  return hit;
}

/// Zweizeilige Beschriftung langer Namen auf der Karte.
const Map<String, String> _mapLabels = {
  'DE-BW': 'BADEN-\nWÜRTTEMBERG',
  'DE-MV': 'MECKLENBURG-\nVORPOMMERN',
  'DE-NW': 'NORDRHEIN-\nWESTFALEN',
  'DE-RP': 'RHEINLAND-\nPFALZ',
  'DE-SH': 'SCHLESWIG-\nHOLSTEIN',
  'DE-ST': 'SACHSEN-\nANHALT',
};

// ---------------------------------------------------------------------------
// MapView
// ---------------------------------------------------------------------------
class MapView extends StatefulWidget {
  const MapView({
    super.key,
    this.facilities = demoFacilities,
    this.active = true,
    this.initialStateId,
    this.initialCategory = 'Frauenhäuser',
    this.onDetails,
    this.onRegionChanged,
  });

  final List<MapFacility> facilities;

  /// Ist die Karte gerade sichtbar? Erst dann wird nach dem Standort gefragt
  /// (die App baut alle Tabs schon beim Start auf).
  final bool active;

  /// Bundesland beim Start (z. B. 'DE-BY'); null = ganz Deutschland.
  /// Liegt ein Standort vor, wird stattdessen dessen Bundesland gewählt.
  final String? initialStateId;
  final String initialCategory;

  /// Wird beim Tippen auf „Details“ aufgerufen. Ohne Callback erscheint ein
  /// einfaches Bottom-Sheet als Platzhalter.
  final ValueChanged<MapFacility>? onDetails;

  /// Wird aufgerufen, wenn ein anderes Bundesland gewählt wurde
  /// (ID, null = ganz Deutschland).
  final ValueChanged<String?>? onRegionChanged;

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> with SingleTickerProviderStateMixin {
  static const double _minScale = 0.3;
  static const double _maxScale = 12;

  /// Freiraum für Suchfeld oben, Buttons rechts und Infokarte unten.
  static const EdgeInsets _fitPadding = EdgeInsets.fromLTRB(24, 84, 76, 120);

  final TransformationController _transform = TransformationController();
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  )..addListener(_onAnimate);
  late final Animation<double> _curve =
      CurvedAnimation(parent: _anim, curve: Curves.easeInOutCubic);
  Matrix4Tween? _tween;

  Size _viewport = Size.zero;
  bool _didInitialFit = false;

  final LocationController _location = LocationController.instance;

  /// Ausgewähltes Bundesland; null = ganz Deutschland.
  late String? _stateId = widget.initialStateId;

  /// Standort, auf den die Karte zuletzt reagiert hat.
  Object? _handledPosition;
  bool _askedThisSession = false;
  late String _category = widget.initialCategory;
  String? _selectedId;
  String? _hoverStateId;

  @override
  void initState() {
    super.initState();
    _location.addListener(_onLocationChanged);
    _location.load().then((_) {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) => _activate());
    });
  }

  @override
  void didUpdateWidget(covariant MapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Nicht direkt aufrufen: didUpdateWidget läuft während des Builds, und
    // ein Dialog (Navigator-Push) mitten im Build blockiert den Navigator
    // dauerhaft. Darum erst nach dem aktuellen Frame.
    if (widget.active && !oldWidget.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _activate());
    }
  }

  @override
  void dispose() {
    _location.removeListener(_onLocationChanged);
    _anim.dispose();
    _transform.dispose();
    super.dispose();
  }

  // ---------------- Daten ----------------

  /// Marker erscheinen erst nach Auswahl eines Bundeslands; in der
  /// Deutschland-Ansicht bleibt die Karte leer.
  List<MapFacility> get _visible => _stateId == null
      ? const []
      : widget.facilities.where((f) => f.stateId == _stateId)
      .where((f) =>
          _category == kMapCategories.first || f.category == _category)
      .toList();

  MapFacility? _selectedOf(List<MapFacility> visible) {
    if (visible.isEmpty) return null;
    return visible.firstWhere(
      (f) => f.id == _selectedId,
      orElse: () => visible.first,
    );
  }

  // ---------------- Kartenbewegung ----------------

  void _onAnimate() {
    final tween = _tween;
    if (tween != null) _transform.value = tween.evaluate(_curve);
  }

  void _animateTo(Matrix4 target) {
    _tween = Matrix4Tween(begin: _transform.value.clone(), end: target);
    _anim.forward(from: 0);
  }

  Matrix4 _fitMatrix(Rect r) {
    var area = _fitPadding.deflateRect(Offset.zero & _viewport);
    if (area.width <= 40 || area.height <= 40) area = Offset.zero & _viewport;
    final s = math
        .min(area.width / r.width, area.height / r.height)
        .clamp(_minScale, _maxScale);
    final t = area.center - r.center * s;
    return Matrix4.translationValues(t.dx, t.dy, 0)
      ..multiply(Matrix4.diagonal3Values(s, s, 1));
  }

  Rect get _germanyBounds => _statePaths.values
      .map((p) => p.getBounds())
      .reduce((a, b) => a.expandToInclude(b));

  void _zoom(double factor) {
    _anim.stop();
    final current = _transform.value.getMaxScaleOnAxis();
    final f = (current * factor).clamp(_minScale, _maxScale) / current;
    if (f == 1) return;
    final c = Offset(_viewport.width / 2, _viewport.height / 2);
    _animateTo(Matrix4.translationValues(c.dx, c.dy, 0)
      ..multiply(Matrix4.diagonal3Values(f, f, 1))
      ..multiply(Matrix4.translationValues(-c.dx, -c.dy, 0))
      ..multiply(_transform.value));
  }

  /// Bundesland wählen; null = ganz Deutschland.
  void _selectState(String? id) {
    if (id != _stateId) {
      setState(() {
        _stateId = id;
        _selectedId = null;
      });
      widget.onRegionChanged?.call(id);
    }
    _animateTo(_fitMatrix(
      id == null ? _germanyBounds : _statePaths[id]!.getBounds(),
    ));
  }

  void _onMapTap(Offset mapPoint) {
    final id = _stateAt(mapPoint);
    if (id != null) _selectState(id);
  }

  void _onMapHover(Offset mapPoint) {
    final id = _stateAt(mapPoint);
    if (id != _hoverStateId) setState(() => _hoverStateId = id);
  }

  // ---------------- Übereinanderliegende Marker ----------------

  /// Abstand in Bildschirmpixeln, ab dem Marker zusammengefasst werden.
  static const double _groupRadius = 26;

  List<_MarkerGroup> _groupMarkers(List<MapFacility> items, Matrix4 m) {
    final groups = <_MarkerGroup>[];
    for (final f in items) {
      final p = MatrixUtils.transformPoint(m, f.mapPosition);
      _MarkerGroup? hit;
      for (final g in groups) {
        if ((g.anchor - p).distance < _groupRadius) {
          hit = g;
          break;
        }
      }
      if (hit == null) {
        hit = _MarkerGroup(p);
        groups.add(hit);
      }
      hit.members.add(f);
    }
    return groups;
  }

  String _groupTitle(List<MapFacility> members) {
    final cities = members.map((f) => f.city).toSet();
    final l = context.l10n;
    return cities.length == 1 && cities.first.isNotEmpty
        ? l.mapGroupTitleIn(members.length, cities.first)
        : l.mapGroupTitleHere(members.length);
  }

  /// Liste aller Einträge eines Sammelmarkers. Liegen die Einträge nicht genau
  /// übereinander, kann man auch hineinzoomen, bis sie sich trennen.
  void _openGroup(List<MapFacility> members, String? selectedId) {
    final bounds = members
        .map((f) => Rect.fromCenter(center: f.mapPosition, width: 0, height: 0))
        .reduce((a, b) => a.expandToInclude(b));
    final canSeparate = bounds.longestSide > 0.05 &&
        _transform.value.getMaxScaleOnAxis() < _maxScale;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.6,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _groupTitle(members),
                        style: Theme.of(sheetContext)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: yanaPurple,
                            ),
                      ),
                    ),
                    if (canSeparate)
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _animateTo(_fitMatrix(bounds.inflate(4)));
                        },
                        icon: const Icon(Icons.zoom_in),
                        label: Text(context.l10n.mapZoomIn),
                      ),
                  ],
                ),
              ),
              if (members.any((f) => f.approximate))
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Text(
                    context.l10n.mapSheltersApproxHint,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF5E5A64),
                    ),
                  ),
                ),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: members.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final f = members[i];
                    final isSelected = f.id == selectedId;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isSelected ? yanaPurple : yanaLight,
                        child: Icon(
                          Icons.place_outlined,
                          color: isSelected ? Colors.white : yanaPurple,
                        ),
                      ),
                      title: Text(
                        f.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(mapCategoryLabel(context.l10n, f.category)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        setState(() => _selectedId = f.id);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Aktionen ----------------

  // ---------------- Standort ----------------

  /// Karte wird sichtbar: einmal fragen bzw. Standort ermitteln.
  Future<void> _activate() async {
    if (!mounted || !widget.active || _askedThisSession) return;
    _askedThisSession = true;
    if (!_location.hasDecided) {
      await _askForLocation();
    } else if (_location.enabled && _location.position == null) {
      await _location.refresh();
    }
  }

  /// Eigener Hinweis vor der Systemabfrage.
  Future<void> _askForLocation() async {
    final allow = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.location_on_outlined, color: yanaPurple),
        title: Text(context.l10n.mapAskLocationTitle),
        content: Text(context.l10n.mapAskLocationText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.mapDontAllow),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: yanaPurple),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.mapAllow),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (allow == true) {
      await _location.enable();
    } else {
      await _location.disable();
    }
    if (mounted && !_location.enabled) _selectState(null);
  }

  /// Reagiert auf neuen Standort: Bundesland wählen und hinzoomen.
  void _onLocationChanged() {
    if (!mounted) return;
    final pos = _location.position;
    if (pos != null && !identical(pos, _handledPosition)) {
      _handledPosition = pos;
      final id = stateIdAt(pos.latitude, pos.longitude);
      if (id != null) _selectState(id);
    }
    setState(() {}); // Punkt/Entfernungen aktualisieren
  }

  /// Button „Mein Standort“.
  Future<void> _locate() async {
    if (!_location.enabled) {
      await _askForLocation();
    } else {
      await _location.refresh();
    }
    if (!mounted) return;
    final pos = _location.position;
    if (pos != null) {
      // Auf den Standort zoomen (Bundesland wird über den Listener gewählt).
      final id = stateIdAt(pos.latitude, pos.longitude);
      if (id != null && id != _stateId) _selectState(id);
      _animateTo(_fitMatrix(Rect.fromCenter(
        center: geoToMap(pos.latitude, pos.longitude),
        width: 60,
        height: 60,
      )));
      return;
    }
    final problem = _location.problem;
    if (problem != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(locationProblemText(context.l10n, problem)),
          action: _location.blockedInSystem
              ? SnackBarAction(
                  label: context.l10n.settings,
                  onPressed: _location.openSystemSettings,
                )
              : null,
        ),
      );
    }
  }

  String? _distanceText(MapFacility f) {
    if (f.approximate) return null; // nur Stadt bekannt -> keine Entfernung
    if (f.distance != null) return f.distance;
    final meters = _location.distanceTo(f.lat, f.lng);
    return meters == null ? null : formatDistance(context.l10n, meters);
  }

  void _openDetails(MapFacility facility) {
    if (widget.onDetails != null) {
      widget.onDetails!(facility);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                facility.name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: yanaPurple,
                    ),
              ),
              const SizedBox(height: 8),
              Text(mapCategoryLabel(context.l10n, facility.category)),
              Text(facility.city),
              const SizedBox(height: 12),
              Text(context.l10n.mapMoreDetailsLater),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    final selected = _selectedOf(visible);
    final l = context.l10n;
    final regionName =
        _stateId == null ? l.germany : _stateById(_stateId!).name;
    final categoryLabel = mapCategoryLabel(l, _category);
    final position = _location.position;

    return LayoutBuilder(
      builder: (context, constraints) {
        _viewport = constraints.biggest;
        if (!_didInitialFit && _viewport.isFinite && !_viewport.isEmpty) {
          // Erster Aufbau: direkt auf Start-Bundesland bzw. Deutschland.
          _didInitialFit = true;
          _transform.value = _fitMatrix(
            _stateId == null
                ? _germanyBounds
                : _statePaths[_stateId]!.getBounds(),
          );
        }


        return Stack(
          children: [
            // Karte: mit Maus/Finger verschiebbar, Mausrad/Pinch zum Zoomen
            Positioned.fill(
              child: ColoredBox(
                color: _MapColors.background,
                child: InteractiveViewer(
                  transformationController: _transform,
                  constrained: false,
                  boundaryMargin: const EdgeInsets.all(double.infinity),
                  minScale: _minScale,
                  maxScale: _maxScale,
                  onInteractionStart: (_) => _anim.stop(),
                  child: MouseRegion(
                    cursor: _hoverStateId == null
                        ? SystemMouseCursors.grab
                        : SystemMouseCursors.click,
                    onHover: (e) => _onMapHover(e.localPosition),
                    onExit: (_) => setState(() => _hoverStateId = null),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) => _onMapTap(d.localPosition),
                      child: CustomPaint(
                        size: _kMapSize,
                        painter: _GermanyPainter(
                          transform: _transform,
                          selectedId: _stateId,
                          hoverId: _hoverStateId,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Marker (immer gleich groß, egal wie weit gezoomt ist).
            // Marker, die auf dem Bildschirm übereinanderliegen, werden zu
            // einem Sammelmarker mit Zahl zusammengefasst.
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _transform,
                builder: (context, _) {
                  final groups = _groupMarkers(visible, _transform.value);
                  // Gruppe mit der Auswahl zuletzt, damit sie oben liegt.
                  bool hasSelected(_MarkerGroup g) =>
                      g.members.any((f) => f.id == selected?.id);
                  final ordered = [
                    ...groups.where((g) => !hasSelected(g)),
                    ...groups.where(hasSelected),
                  ];
                  return Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      if (position != null)
                        _UserDot(
                          screenPosition: MatrixUtils.transformPoint(
                            _transform.value,
                            geoToMap(position.latitude, position.longitude),
                          ),
                        ),
                      for (final g in ordered)
                        if (g.members.length == 1)
                          _MapMarker(
                            facility: g.members.first,
                            screenPosition: g.anchor,
                            selected: hasSelected(g),
                            onTap: () => setState(
                                () => _selectedId = g.members.first.id),
                          )
                        else
                          _ClusterMarker(
                            count: g.members.length,
                            screenPosition: g.anchor,
                            selected: hasSelected(g),
                            label: _groupTitle(g.members),
                            onTap: () => _openGroup(g.members, selected?.id),
                          ),
                    ],
                  );
                },
              ),
            ),

            // Kategorie-Auswahl
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: _CategorySelector(
                label: l.mapCategoryIn(categoryLabel, regionName),
                current: _category,
                onSelected: (value) => setState(() {
                  _category = value;
                  _selectedId = null;
                }),
              ),
            ),

            // Zoom, ganz Deutschland, Standort
            Positioned(
              top: 88,
              right: 16,
              child: Column(
                children: [
                  _ZoomControls(
                    onZoomIn: () => _zoom(1.5),
                    onZoomOut: () => _zoom(1 / 1.5),
                  ),
                  const SizedBox(height: 14),
                  _RoundIconButton(
                    icon: Icons.zoom_out_map,
                    tooltip: l.mapShowAllGermany,
                    onPressed: () => _selectState(null),
                  ),
                  const SizedBox(height: 10),
                  _RoundIconButton(
                    icon: _location.busy
                        ? Icons.hourglass_top
                        : (position != null
                            ? Icons.my_location
                            : Icons.location_searching),
                    tooltip: l.mapMyLocation,
                    onPressed: _location.busy ? null : _locate,
                  ),
                ],
              ),
            ),

            // Info-Karte unten
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: selected == null
                  ? _InfoCard(
                      child: Text(
                        _stateId == null
                            ? l.mapTapState
                            : l.mapNoEntries(categoryLabel, regionName),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : _FacilityCard(
                      facility: selected,
                      distanceText: _distanceText(selected),
                      onDetails: () => _openDetails(selected),
                    ),
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Farben
// ---------------------------------------------------------------------------
class _MapColors {
  static const background = Color(0xFFE7E6EB);
  static const stateFill = Color(0xFFF4F3F6);
  static const stateHover = Color(0xFFEDE4F6);
  static const stateBorder = Color(0xFFCFCBD6);
  static const selectedFill = Color(0xFFFBF8FE);
  static const marker = Color(0xFF8E8A93);
  static const cluster = Color(0xFF6F6A76);
  static const label = Color(0xFF8A8790);
}

// ---------------------------------------------------------------------------
// Zeichnung der Bundesländer
// ---------------------------------------------------------------------------
class _GermanyPainter extends CustomPainter {
  _GermanyPainter({
    required this.transform,
    required this.selectedId,
    required this.hoverId,
  }) : super(repaint: transform);

  final TransformationController transform;
  final String? selectedId;
  final String? hoverId;

  static const _cityStates = {'DE-BE', 'DE-HB', 'DE-HH'};

  @override
  void paint(Canvas canvas, Size size) {
    // Linien und Schrift bleiben beim Zoomen gleich groß.
    final s = transform.value.getMaxScaleOnAxis();

    final border = Paint()
      ..color = _MapColors.stateBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 / s
      ..strokeJoin = StrokeJoin.round;

    for (final st in _germanStates) {
      if (st.id == selectedId) continue;
      final path = _statePaths[st.id]!;
      canvas.drawPath(
        path,
        Paint()
          ..color =
              st.id == hoverId ? _MapColors.stateHover : _MapColors.stateFill,
      );
      canvas.drawPath(path, border);
    }

    // Ausgewähltes Bundesland zuletzt, mit lila Grenze
    final sel = selectedId == null ? null : _statePaths[selectedId];
    if (sel != null) {
      canvas.drawPath(sel, Paint()..color = _MapColors.selectedFill);
      canvas.drawPath(
        sel,
        Paint()
          ..color = yanaPurple
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 / s
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Beschriftungen
    for (final st in _germanStates) {
      final isSelected = st.id == selectedId;
      if (_cityStates.contains(st.id) && !isSelected && s < 2.5) continue;
      _text(
        canvas,
        _mapLabels[st.id] ?? st.name.toUpperCase(),
        st.label,
        TextStyle(
          fontSize: (isSelected ? 13 : 10.5) / s,
          letterSpacing: (isSelected ? 2.5 : 1.2) / s,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          color: isSelected ? yanaPurple : _MapColors.label,
          height: 1.15,
        ),
      );
    }
  }

  void _text(Canvas canvas, String text, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  @override
  bool shouldRepaint(covariant _GermanyPainter old) =>
      old.selectedId != selectedId ||
      old.hoverId != hoverId ||
      old.transform != transform;
}

// ---------------------------------------------------------------------------
// Marker
// ---------------------------------------------------------------------------
class _MapMarker extends StatelessWidget {
  const _MapMarker({
    required this.facility,
    required this.screenPosition,
    required this.selected,
    required this.onTap,
  });

  final MapFacility facility;
  final Offset screenPosition;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconSize = selected ? 54.0 : 38.0;
    return Positioned(
      left: screenPosition.dx - iconSize / 2,
      top: screenPosition.dy - iconSize * 0.92,
      child: Semantics(
        button: true,
        selected: selected,
        label: '${facility.name}, ${facility.city}',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Icon(
              Icons.location_on,
              size: iconSize,
              color: selected ? yanaPurple : _MapColors.marker,
            ),
          ),
        ),
      ),
    );
  }
}

/// Eigener Standort: lila Punkt mit hellem Hof.
class _UserDot extends StatelessWidget {
  const _UserDot({required this.screenPosition});

  final Offset screenPosition;

  static const double _size = 26;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: screenPosition.dx - _size / 2,
      top: screenPosition.dy - _size / 2,
      child: IgnorePointer(
        child: Semantics(
          label: context.l10n.mapYourLocation,
          child: Container(
            width: _size,
            height: _size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: yanaPurple.withValues(alpha: 0.18),
            ),
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: yanaPurple,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: const [
                  BoxShadow(color: Color(0x33000000), blurRadius: 4),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MarkerGroup {
  _MarkerGroup(this.anchor);

  /// Bildschirmposition des Markers (Position des ersten Eintrags).
  final Offset anchor;
  final List<MapFacility> members = [];
}

/// Marker für mehrere Einträge an (fast) derselben Stelle, mit Anzahl.
class _ClusterMarker extends StatelessWidget {
  const _ClusterMarker({
    required this.count,
    required this.screenPosition,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final int count;
  final Offset screenPosition;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconSize = selected ? 54.0 : 44.0;
    return Positioned(
      left: screenPosition.dx - iconSize / 2,
      top: screenPosition.dy - iconSize * 0.92,
      child: Semantics(
        button: true,
        selected: selected,
        label: context.l10n.mapTapForList(label),
        child: Tooltip(
          message: label,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: SizedBox(
                width: iconSize,
                height: iconSize,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.location_on,
                      size: iconSize,
                      color: selected ? yanaPurple : _MapColors.cluster,
                    ),
                    Positioned(
                      right: -6,
                      top: -4,
                      child: Container(
                        constraints:
                            const BoxConstraints(minWidth: 22, minHeight: 22),
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? Colors.white : yanaPurple,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: selected ? yanaPurple : Colors.white,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: selected ? yanaPurple : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bedienelemente
// ---------------------------------------------------------------------------
const _cardShadow = [
  BoxShadow(color: Color(0x1A000000), blurRadius: 16, offset: Offset(0, 4)),
];

class _CategorySelector extends StatelessWidget {
  const _CategorySelector({
    required this.label,
    required this.current,
    required this.onSelected,
  });

  final String label;
  final String current;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _cardShadow,
      ),
      child: PopupMenuButton<String>(
        tooltip: context.l10n.mapChooseCategory,
        onSelected: onSelected,
        color: Colors.white,
        position: PopupMenuPosition.under,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        itemBuilder: (_) => [
          for (final c in kMapCategories)
            CheckedPopupMenuItem(
              value: c,
              checked: c == current,
              child: Text(mapCategoryLabel(context.l10n, c)),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              const Icon(Icons.place_outlined, color: yanaPurple),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F1B24),
                  ),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, color: yanaPurple),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoomControls extends StatelessWidget {
  const _ZoomControls({required this.onZoomIn, required this.onZoomOut});

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: _cardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: context.l10n.mapEnlarge,
            icon: const Icon(Icons.add),
            onPressed: onZoomIn,
          ),
          const SizedBox(width: 30, child: Divider(height: 1)),
          IconButton(
            tooltip: context.l10n.mapShrink,
            icon: const Icon(Icons.remove),
            onPressed: onZoomOut,
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: _cardShadow,
      ),
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: yanaPurple),
        onPressed: onPressed,
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: _cardShadow,
      ),
      child: child,
    );
  }
}

class _FacilityCard extends StatelessWidget {
  const _FacilityCard({
    required this.facility,
    required this.onDetails,
    this.distanceText,
  });

  final MapFacility facility;
  final VoidCallback onDetails;

  /// „etwa 2 km entfernt“ oder null (kein Standort / nur ungefähre Lage).
  final String? distanceText;

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: yanaLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.place_outlined, color: yanaPurple),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  facility.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F1B24),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    facility.city,
                    if (facility.approximate) context.l10n.mapApproximateLocation,
                    if (distanceText != null) distanceText!,
                  ].where((t) => t.isNotEmpty).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF5E5A64)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: yanaPurple,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: onDetails,
            child: Text(
              context.l10n.details,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
