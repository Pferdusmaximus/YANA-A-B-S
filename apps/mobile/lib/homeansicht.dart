import 'package:flutter/material.dart';

import 'app/app_theme.dart';
import 'core/language/l10n.dart';
import 'core/utils/phone_launcher.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  // Quick Calls: (Beschriftung, Telefonnummer)
  static List<(String, String)> _quickCalls(AppLocalizations l) => [
    (l.quickCallViolenceAgainstWomen, '116016'),
    (l.quickCallSexualAbuse, '08002255530'),
    (l.quickCallMen, '08001239900'),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
        child: Column(
          children: [
            SizedBox(
              width: 240,
              height: 240,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  textStyle: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  backgroundColor: const Color.fromARGB(255, 198, 8, 8),
                  shape: CircleBorder(
                    side: BorderSide(
                      color: const Color.fromARGB(255, 146, 0, 0),
                      width: 4,
                    ),
                  
                  ),
                ),
                onPressed: () => _showEmergencyDialog(context),
                child: Text(context.l10n.emergency),
              ),
            ),
            const SizedBox(height: 50),
            for (final (label, number) in _quickCalls(context.l10n)) ...[
              _WideButton(
                label: label,
                onPressed: () => callNumber(number),
              ),
              const SizedBox(height: 15),
            ],
          ],
        ),
      ),
    );
  }

  void _showEmergencyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.l10n.emergency),
        content: Text(context.l10n.emergencyQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => callNumber('110'),
            child: Text(context.l10n.police110),
          ),
          FilledButton(
            onPressed: () => callNumber('112'),
            child: Text(context.l10n.ambulance112),
          ),
        ],
      ),
    );
  }
}

class _WideButton extends StatelessWidget {
  const _WideButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor:yanaPurple,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}
