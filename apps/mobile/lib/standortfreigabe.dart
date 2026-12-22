import 'package:flutter/material.dart';

import 'app/app_theme.dart';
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
        content: Text(_location.problem!),
        action: SnackBarAction(
          label: 'Einstellungen',
          onPressed: _location.openSystemSettings,
        ),
      ),
    );
  }

  ({IconData icon, String title, String? text}) _status() {
    if (_location.busy) {
      return (
        icon: Icons.hourglass_top,
        title: 'Standort wird ermittelt …',
        text: null,
      );
    }
    final pos = _location.position;
    if (_location.enabled && pos != null) {
      final id = stateIdAt(pos.latitude, pos.longitude);
      return (
        icon: Icons.check_circle_outline,
        title: 'Standort wird verwendet',
        text: id == null
            ? 'Dein Standort liegt außerhalb Deutschlands.'
            : 'Die Karte startet in ${stateName(id)}.',
      );
    }
    if (_location.problem != null) {
      return (
        icon: Icons.error_outline,
        title: 'Kein Standort',
        text: _location.problem,
      );
    }
    return (
      icon: Icons.location_off_outlined,
      title: 'Standort wird nicht verwendet',
      text: 'Die Karte zeigt ganz Deutschland ohne Entfernungsangaben.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = _status();

    return Scaffold(
      backgroundColor: yanaBg,
      appBar: AppBar(
        backgroundColor: yanaBg,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          'Standortfreigabe',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Card(
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              activeThumbColor: yanaPurple,
              title: const Text(
                'Standort verwenden',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Für dein Bundesland auf der Karte und die Entfernung '
                'zu Hilfestellen.',
              ),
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
                      tooltip: 'Standort aktualisieren',
                      icon: const Icon(Icons.refresh, color: yanaPurple),
                      onPressed: _location.refresh,
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 24),
          const _InfoText(
            title: 'Was passiert mit meinem Standort?',
            text: 'Dein Standort wird nur auf deinem Gerät verwendet. YANA '
                'speichert ihn nicht und sendet ihn nicht an unseren Server. '
                'Gespeichert wird nur, ob du die Standortfreigabe '
                'eingeschaltet hast.',
          ),
          const SizedBox(height: 16),
          const _InfoText(
            title: 'Frauenhäuser',
            text: 'Frauenhäuser werden zum Schutz der Bewohnerinnen nur mit '
                'ihrer Stadt angezeigt. Deshalb gibt es bei ihnen keine '
                'Entfernungsangabe.',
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
            label: const Text('Berechtigung in den Geräteeinstellungen'),
          ),
          const SizedBox(height: 8),
          const Text(
            'Dort kannst du den Standortzugriff für YANA ganz entziehen oder '
            'wieder erlauben, falls du ihn früher abgelehnt hast.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF5E5A64)),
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
