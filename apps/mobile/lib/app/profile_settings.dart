import 'package:flutter/material.dart';

import '../core/language/l10n.dart';
import '../einstellungen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.l10n.settings)),
        body: const Einstellungen(),
      );
}
