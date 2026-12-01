import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app/app_theme.dart';
import 'core/utils/phone_launcher.dart';
import 'features/help/data/help_model.dart';
import 'features/help/data/help_repository.dart';
import 'features/help/logic/help_filter.dart';
import 'shared/widgets/error_view.dart';
import 'shared/widgets/general_info_dropdown.dart';

/// Allgemeine Hilfestellenübersicht. Mit onlyCategory kann eine bestehende
/// Spezialseite (Frauenhaus, rechtliche/psychische Hilfe) wiederverwendet werden.
class HelpFacilityScreen extends StatefulWidget {
  const HelpFacilityScreen({
    super.key,
    this.title = 'Hilfestellen',
    this.info,
    this.onlyCategory,
  });

  final String title;
  final String? info;
  final String? onlyCategory;

  @override
  State<HelpFacilityScreen> createState() => _HelpFacilityScreenState();
}

class _HelpFacilityScreenState extends State<HelpFacilityScreen> {
  final HelpRepository _repository = HelpRepository();
  late Future<List<HelpFacility>> _future;

  String _query = '';
  String _selectedCategory = HelpCategories.all;

  @override
  void initState() {
    super.initState();
    _future = _repository.getHelpFacilities();
  }

  void _reload() {
    setState(() => _future = _repository.getHelpFacilities());
  }

  List<String> _subtitleLines(HelpFacility facility) => <String?>[
        facility.categoryName,
        facility.address,
        facility.openingHours,
      ]
          .whereType<String>()
          .where((value) => value.trim().isNotEmpty)
          .toList();

  Uri? _websiteUri(String? website) {
    if (website == null || website.trim().isEmpty) return null;
    final uri = Uri.tryParse(website.trim());
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      return null;
    }
    return uri;
  }

  void _showDetails(HelpFacility facility) {
    final phone = facility.phone?.trim();
    final email = facility.email?.trim();
    final website = _websiteUri(facility.website);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        top: false,
        child: FractionallySizedBox(
          heightFactor: 0.65,
          child: SingleChildScrollView(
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
                const SizedBox(height: 12),
                for (final value in <String?>[
                  facility.categoryName,
                  facility.type,
                  facility.address,
                  facility.openingHours,
                ])
                  if (value != null && value.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(value),
                    ),
                if (phone != null && phone.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('Telefon: $phone'),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: yanaPurple),
                    onPressed: () => callNumber(phone),
                    icon: const Icon(Icons.call),
                    label: const Text('Anrufen'),
                  ),
                ],
                if (email != null && email.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('E-Mail: $email'),
                  TextButton.icon(
                    onPressed: () => launchUrl(Uri(
                      scheme: 'mailto',
                      path: email,
                    )),
                    icon: const Icon(Icons.email_outlined),
                    label: const Text('E-Mail schreiben'),
                  ),
                ],
                if (website != null) ...[
                  const SizedBox(height: 12),
                  Text('Website: ${facility.website}'),
                  TextButton.icon(
                    onPressed: () => launchUrl(
                      website,
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Website öffnen'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: yanaBg,
      appBar: AppBar(
        backgroundColor: yanaBg,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          if (widget.info != null) GeneralInfoDropdown(text: widget.info!),
          Expanded(
            child: FutureBuilder<List<HelpFacility>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(onRetry: _reload);
                }

                final all = snapshot.data ?? [];
                if (all.isEmpty) {
                  return const Center(child: Text('Keine Einträge vorhanden.'));
                }

                final activeCategory =
                    widget.onlyCategory ?? _selectedCategory;
                final filtered = filterHelpFacilities(
                  all,
                  category: activeCategory,
                  query: _query,
                );

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: TextField(
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          hintText: 'Suche nach Name, Ort oder Thema …',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: EdgeInsets.zero,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: yanaLight),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: yanaLight),
                          ),
                        ),
                      ),
                    ),
                    if (widget.onlyCategory == null)
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: HelpCategories.filters.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, index) {
                            final category = HelpCategories.filters[index];
                            final selected = category == _selectedCategory;
                            return ChoiceChip(
                              label: Text(category),
                              selected: selected,
                              showCheckmark: false,
                              selectedColor: yanaPurple,
                              backgroundColor: yanaLight,
                              side: BorderSide.none,
                              labelStyle: TextStyle(
                                color: selected ? Colors.white : yanaPurple,
                                fontWeight: FontWeight.w600,
                              ),
                              onSelected: (_) => setState(
                                () => _selectedCategory = category,
                              ),
                            );
                          },
                        ),
                      ),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32),
                                child: Text(
                                  'Keine passende Hilfestelle gefunden.',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final facility = filtered[index];
                                final lines = _subtitleLines(facility);
                                final phone = facility.phone;
                                return ListTile(
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  leading: const CircleAvatar(
                                    backgroundColor: yanaLight,
                                    child: Icon(
                                      Icons.place_outlined,
                                      color: yanaPurple,
                                    ),
                                  ),
                                  title: Text(
                                    facility.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: lines.isEmpty
                                      ? null
                                      : Text(lines.join('\n')),
                                  isThreeLine: lines.length > 1,
                                  trailing: phone != null && phone.isNotEmpty
                                      ? IconButton(
                                          tooltip: 'Anrufen',
                                          icon: const Icon(
                                            Icons.call,
                                            color: yanaPurple,
                                          ),
                                          onPressed: () => callNumber(phone),
                                        )
                                      : const Icon(Icons.chevron_right),
                                  onTap: () => _showDetails(facility),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
