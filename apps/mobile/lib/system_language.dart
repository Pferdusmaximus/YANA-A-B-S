import 'package:flutter/material.dart';

import 'app/app_theme.dart';
import 'core/language/app_language.dart';
import 'core/language/l10n.dart';

class SystemLanguageScreen extends StatefulWidget {
  const SystemLanguageScreen({super.key});

  @override
  State<SystemLanguageScreen> createState() => _SystemLanguageScreenState();
}

class _SystemLanguageScreenState extends State<SystemLanguageScreen> {
  final AppLanguageController _language = AppLanguageController.instance;
  late Locale _selectedLocale;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedLocale = _language.locale;
    _language.addListener(_update);
  }

  @override
  void dispose() {
    _language.removeListener(_update);
    super.dispose();
  }

  void _update() {
    if (mounted) {
      setState(() {
        _selectedLocale = _language.locale;
      });
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    await _language.setLocale(_selectedLocale);

    if (!mounted) return;
    setState(() => _isSaving = false);
    // Meldung direkt in der neuen Sprache (der Kontext kennt evtl. noch die alte).
    final saved = lookupAppLocalizations(_selectedLocale).languageSaved;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(saved)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: yanaBg,
      appBar: AppBar(
        backgroundColor: yanaBg,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          l.settingLanguage,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l.languageChoose,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          RadioGroup<Locale>(
            groupValue: _selectedLocale,
            onChanged: (locale) {
              if (locale != null) {
                setState(() => _selectedLocale = locale);
              }
            },
            child: Column(
              children: [
                for (final option in AppLanguageController.options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      clipBehavior: Clip.antiAlias,
                      child: RadioListTile<Locale>(
                        value: option.locale,
                        activeColor: yanaPurple,
                        title: Text(option.nativeName),
                        secondary: Text(
                          option.locale.languageCode.toUpperCase(),
                          style: const TextStyle(
                            color: yanaPurple,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: yanaPurple,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_isSaving ? l.languageSaving : l.languageSave),
            ),
          ),
        ],
      ),
    );
  }
}
