import 'package:flutter/material.dart';

import 'app/app_theme.dart';
import 'core/language/l10n.dart';
import 'core/location/location_controller.dart';
import 'features/map/map.dart' show stateIdAt, stateName;

/// Einstellungsseite „Standortfreigabe“.
/// Schaltet die Standortnutzung in YANA ein/aus und zeigt den aktuellen Stand.
class StandortfreigabeScreen extends StatefulWidget {
  const StandortfreigabeScreen({super.key});

  @override
  State<StandortfreigabeScreen> createState() => _StandortfreigabeScreenState();
}

class _StandortfreigabeScreenState extends State<StandortfreigabeScreen> {
  final LocationController _location = LocationController.instance;

  @override
  void initState() {
    super.initState();
    _location.addListener(_update);
    _location.load().then((_) {
      if (_location.enabled && _location.position == null) _location.refresh();
    });
  }

  @override
  void dispose() {
    _location.removeListener(_update);
    super.dispose();
  }

  void _update() {
    if (mounted) setState(() {});
  }

  Future<void> _toggle(bool on) async {
    if (!on) {
      await _location.disable();
      return;
    }
    final ok = await _location.enable();
    if (!mounted || ok || _location.problem == null) return;
    // Hat das System den Zugriff verweigert, springt der Schalter zurück –
    // kurz erklären, warum, und den Weg in die Geräteeinstellungen anbieten.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(locationProblemText(context.l10n, _location.problem!)),
        action: SnackBarAction(
          label: context.l10n.settings,
          onPressed: _location.openSystemSettings,
        ),
      ),
    );
  }

  ({IconData icon, String title, String? text}) _status(AppLocalizations l) {
    if (_location.busy) {
      return (
        icon: Icons.hourglass_top,
        title: l.locationDetermining,
        text: null,
      );
    }
    final pos = _location.position;
    if (_location.enabled && pos != null) {
      final id = stateIdAt(pos.latitude, pos.longitude);
      return (
        icon: Icons.check_circle_outline,
        title: l.locationInUse,
        text: id == null
            ? l.locationOutsideGermany
            : l.locationMapStartsIn(stateName(id)),
      );
    }
    final problem = _location.problem;
    if (problem != null) {
      return (
        icon: Icons.error_outline,
        title: l.locationNone,
        text: locationProblemText(l, problem),
      );
    }
    return (
      icon: Icons.location_off_outlined,
      title: l.locationNotUsed,
      text: l.locationNotUsedText,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final status = _status(l);

    return Scaffold(
      backgroundColor: yanaBg,
      appBar: AppBar(
        backgroundColor: yanaBg,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          l.settingLocation,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Card(
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              activeThumbColor: yanaPurple,
              title: Text(
                l.locationUse,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(l.locationUseSubtitle),
              value: _location.enabled,
              onChanged: _location.busy ? null : _toggle,
            ),
          ),
          const SizedBox(height: 12),
          _Card(
            child: ListTile(
              leading: Icon(status.icon, color: yanaPurple),
              title: Text(
                status.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: status.text == null ? null : Text(status.text!),
              trailing: _location.enabled && !_location.busy
                  ? IconButton(
                      tooltip: l.locationRefresh,
                      icon: const Icon(Icons.refresh, color: yanaPurple),
                      onPressed: _location.refresh,
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 24),
          _InfoText(
            title: l.locationWhatHappensTitle,
            text: l.locationWhatHappensText,
          ),
          const SizedBox(height: 16),
          _InfoText(
            title: l.categoryShelters,
            text: l.locationSheltersText,
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: yanaPurple,
              side: const BorderSide(color: yanaPurple),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: _location.openSystemSettings,
            icon: const Icon(Icons.settings_outlined),
            label: Text(l.locationSystemPermission),
          ),
          const SizedBox(height: 8),
          Text(
            l.locationSystemPermissionHint,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF5E5A64)),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _InfoText extends StatelessWidget {
  const _InfoText({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: yanaPurple,
          ),
        ),
        const SizedBox(height: 4),
        Text(text),
      ],
    );
  }
}
