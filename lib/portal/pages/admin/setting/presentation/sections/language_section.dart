import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/providers/settings_provider.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/widgets/settings_card.dart';

class LanguageSection extends ConsumerWidget {
  const LanguageSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);
    final prefs = state.userPreferences;
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);

    Widget buildDropdownRow(String label, String value, List<String> options,
        Function(String) onChanged) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: theme.textTheme.bodyLarge?.color),
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  border: Border.all(
                      color: theme.dividerColor.withValues(alpha: 0.2)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: value,
                    isExpanded: true,
                    icon: const Icon(Icons.expand_more, size: 20),
                    onChanged: (v) {
                      if (v != null) onChanged(v);
                    },
                    items: options.map((String opt) {
                      return DropdownMenuItem<String>(
                        value: opt,
                        child: Text(opt, style: const TextStyle(fontSize: 14)),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsCard(
          title: 'Language & Region',
          subtitle: 'Customize your language and formatting preferences.',
          child: Column(
            children: [
              buildDropdownRow(
                'Display Language',
                prefs.language,
                ['en', 'ar', 'fr', 'es'],
                (v) =>
                    notifier.saveUserPreferences(prefs.copyWith(language: v)),
              ),
              const SettingsDivider(),
              buildDropdownRow(
                'Date Format',
                prefs.dateFormat,
                ['DD/MM/YYYY', 'MM/DD/YYYY', 'YYYY-MM-DD'],
                (v) =>
                    notifier.saveUserPreferences(prefs.copyWith(dateFormat: v)),
              ),
              const SettingsDivider(),
              buildDropdownRow(
                'Time Format',
                prefs.timeFormat,
                ['12h', '24h'],
                (v) =>
                    notifier.saveUserPreferences(prefs.copyWith(timeFormat: v)),
              ),
              const SettingsDivider(),
              buildDropdownRow(
                'Timezone',
                prefs.timezone,
                ['UTC+3', 'UTC+4', 'UTC+0', 'UTC-5', 'UTC-8'],
                (v) =>
                    notifier.saveUserPreferences(prefs.copyWith(timezone: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
