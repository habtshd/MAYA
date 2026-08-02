import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/theme_provider.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/widgets/settings_card.dart';

class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeProvider);

    Widget buildThemeCard(ThemeMode mode, String label, IconData icon) {
      final isSelected = themeMode == mode;
      return Expanded(
        child: GestureDetector(
          onTap: () {
            ref.read(themeProvider.notifier).setTheme(mode);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFDB8750).withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFDB8750)
                    : theme.dividerColor.withValues(alpha: 0.2),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              children: [
                Icon(icon,
                    size: 32,
                    color: isSelected
                        ? const Color(0xFFDB8750)
                        : theme.iconTheme.color?.withValues(alpha: 0.6)),
                const SizedBox(height: 12),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFFDB8750)
                        : theme.textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsCard(
          title: 'Theme Preferences',
          subtitle: 'Choose how Maya looks on this device.',
          child: Column(
            children: [
              Row(
                children: [
                  buildThemeCard(
                      ThemeMode.light, 'Light Mode', Icons.light_mode_outlined),
                  const SizedBox(width: 16),
                  buildThemeCard(
                      ThemeMode.dark, 'Dark Mode', Icons.dark_mode_outlined),
                  const SizedBox(width: 16),
                  buildThemeCard(ThemeMode.system, 'System Match',
                      Icons.settings_system_daydream_outlined),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SettingsCard(
          title: 'Brand Appearance',
          subtitle: 'Customize the primary color scheme.',
          child: Opacity(
            opacity: 0.6,
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFFDB8750),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 16),
                    Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.grey.withValues(alpha: 0.2)))),
                    const SizedBox(width: 16),
                    Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                            color: const Color(0xFF803B83),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.grey.withValues(alpha: 0.2)))),
                    const SizedBox(width: 16),
                    Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.grey.withValues(alpha: 0.2)))),
                  ],
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.grey),
                    SizedBox(width: 8),
                    Text(
                        'Custom branding is locked for your organization level.',
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
