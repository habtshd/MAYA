import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:maya_flutter/shared/widgets/maya_button.dart';
import 'package:maya_flutter/shared/widgets/responsive_layout.dart';
import 'package:maya_flutter/shared/features/auth/presentation/providers/auth_provider.dart';

import 'package:maya_flutter/portal/pages/admin/setting/presentation/providers/settings_provider.dart';

// Sections
import 'package:maya_flutter/portal/pages/admin/setting/presentation/sections/appearance_section.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/sections/data_storage_section.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/sections/help_section.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/sections/integrations_section.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/sections/language_section.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/sections/notifications_section.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/sections/organization_section.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/sections/permissions_section.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/sections/profile_section.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/sections/security_section.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/sections/system_section.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/sections/user_management_section.dart';

// Widgets
import 'package:maya_flutter/portal/pages/admin/setting/presentation/widgets/settings_nav_item.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/widgets/settings_section_tile.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int _selectedIndex = 0;
  bool _showMobileDetail = false;

  final List<Map<String, dynamic>> _sections = [
    {
      'title': 'Profile & Account',
      'icon': Icons.person_outline,
      'color': const Color(0xFF3B82F6),
      'adminOnly': false
    },
    {
      'title': 'Appearance',
      'icon': Icons.palette_outlined,
      'color': const Color(0xFF10B981),
      'adminOnly': false
    },
    {
      'title': 'Notifications',
      'icon': Icons.notifications_outlined,
      'color': const Color(0xFFDB8750),
      'adminOnly': false
    },
    {
      'title': 'Security & Privacy',
      'icon': Icons.shield_outlined,
      'color': Colors.green,
      'adminOnly': false
    },
    {
      'title': 'Language & Region',
      'icon': Icons.language,
      'color': const Color(0xFF803B83),
      'adminOnly': false
    },
    {
      'title': 'Organization Settings',
      'icon': Icons.domain,
      'color': const Color(0xFF3B82F6),
      'adminOnly': true
    },
    {
      'title': 'User Management',
      'icon': Icons.manage_accounts_outlined,
      'color': const Color(0xFF10B981),
      'adminOnly': true
    },
    {
      'title': 'Permissions Matrix',
      'icon': Icons.admin_panel_settings_outlined,
      'color': const Color(0xFF803B83),
      'adminOnly': true
    },
    {
      'title': 'Integrations',
      'icon': Icons.extension_outlined,
      'color': const Color(0xFFDB8750),
      'adminOnly': true
    },
    {
      'title': 'Data & Storage',
      'icon': Icons.cloud_outlined,
      'color': const Color(0xFF3B82F6),
      'adminOnly': true
    },
    {
      'title': 'System Settings',
      'icon': Icons.settings_system_daydream_outlined,
      'color': const Color(0xFF10B981),
      'adminOnly': true
    },
    {
      'title': 'Help & Support',
      'icon': Icons.help_outline,
      'color': const Color(0xFF803B83),
      'adminOnly': false
    },
  ];

  Widget _buildContent(String role, String email) {
    switch (_selectedIndex) {
      case 0:
        return ProfileSection(role: role, email: email);
      case 1:
        return const AppearanceSection();
      case 2:
        return const NotificationsSection();
      case 3:
        return const SecuritySection();
      case 4:
        return const LanguageSection();
      case 5:
        return const OrganizationSection();
      case 6:
        return const UserManagementSection();
      case 7:
        return const PermissionsSection();
      case 8:
        return const IntegrationsSection();
      case 9:
        return const DataStorageSection();
      case 10:
        return const SystemSection();
      case 11:
        return const HelpSection();
      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final role = user?.role ?? 'admin';
    final email = user?.email ?? 'admin@mayaschool.edu';

    // Filter sections based on role
    final availableSections =
        _sections.where((s) => !s['adminOnly'] || role == 'admin').toList();

    // Ensure selected index is valid
    if (_selectedIndex >= availableSections.length) {
      _selectedIndex = 0;
    }

    final state = ref.watch(settingsProvider);

    // Show messages if any
    ref.listen<SettingsState>(settingsProvider, (previous, current) {
      if (current.successMessage != null &&
          (previous?.successMessage != current.successMessage)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(current.successMessage!),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      if (current.errorMessage != null &&
          (previous?.errorMessage != current.errorMessage)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(current.errorMessage!),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    if (state.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    Widget buildDesktopLayout() {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Navigation Panel
            Container(
              width: 260,
              decoration: BoxDecoration(
                color: theme.cardColor,
                border: Border(
                    right: BorderSide(
                        color: theme.dividerColor.withValues(alpha: 0.1))),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 32, 24, 24),
                    child: Text('Settings',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold)),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: 24),
                      children: [
                        const SettingsNavSectionLabel(label: 'Personal'),
                        for (int i = 0; i < 5; i++)
                          if (availableSections.contains(_sections[i]))
                            SettingsNavItem(
                              icon: _sections[i]['icon'] as IconData,
                              label: _sections[i]['title'] as String,
                              isSelected: _selectedIndex ==
                                  availableSections.indexOf(_sections[i]),
                              onTap: () => setState(() => _selectedIndex =
                                  availableSections.indexOf(_sections[i])),
                              isAdminOnly: _sections[i]['adminOnly'] as bool,
                            ),
                        if (role == 'admin') ...[
                          const SettingsNavSectionLabel(
                              label: 'Administration'),
                          for (int i = 5; i < 11; i++)
                            if (availableSections.contains(_sections[i]))
                              SettingsNavItem(
                                icon: _sections[i]['icon'] as IconData,
                                label: _sections[i]['title'] as String,
                                isSelected: _selectedIndex ==
                                    availableSections.indexOf(_sections[i]),
                                onTap: () => setState(() => _selectedIndex =
                                    availableSections.indexOf(_sections[i])),
                                isAdminOnly: _sections[i]['adminOnly'] as bool,
                              ),
                        ],
                        const SettingsNavSectionLabel(label: 'Support'),
                        if (availableSections.contains(_sections[11]))
                          SettingsNavItem(
                            icon: _sections[11]['icon'] as IconData,
                            label: _sections[11]['title'] as String,
                            isSelected: _selectedIndex ==
                                availableSections.indexOf(_sections[11]),
                            onTap: () => setState(() => _selectedIndex =
                                availableSections.indexOf(_sections[11])),
                            isAdminOnly: _sections[11]['adminOnly'] as bool,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Main Content Area
            Expanded(
              child: Scaffold(
                backgroundColor: theme.scaffoldBackgroundColor,
                appBar: AppBar(
                  centerTitle: false,
                  title: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: SizedBox(
                        width: double.infinity,
                        child: Text(
                          availableSections[_selectedIndex]['title'] as String,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  backgroundColor: theme.scaffoldBackgroundColor,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                ),
                body: MayaFadeSlideIn(
                  key: ValueKey(_selectedIndex),
                  child: ListView(
                    padding: const EdgeInsets.all(32),
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 900),
                          child: _buildContent(role, email),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget buildMobileLayout() {
      if (_showMobileDetail) {
        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            title: Text(availableSections[_selectedIndex]['title'] as String),
            backgroundColor: theme.cardColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => setState(() => _showMobileDetail = false),
            ),
          ),
          body: MayaFadeSlideIn(
            key: ValueKey(_selectedIndex),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: _buildContent(role, email),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      }

      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Settings'),
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Text('PERSONAL',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                              letterSpacing: 1.2)),
                    ),
                    for (int i = 0; i < 5; i++)
                      if (availableSections.contains(_sections[i]))
                        SettingsSectionTile(
                          icon: _sections[i]['icon'] as IconData,
                          iconColor: _sections[i]['color'] as Color,
                          title: _sections[i]['title'] as String,
                          isAdminOnly: _sections[i]['adminOnly'] as bool,
                          onTap: () {
                            setState(() {
                              _selectedIndex =
                                  availableSections.indexOf(_sections[i]);
                              _showMobileDetail = true;
                            });
                          },
                        ),
                    if (role == 'admin') ...[
                      const Padding(
                        padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
                        child: Text('ADMINISTRATION',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                                letterSpacing: 1.2)),
                      ),
                      for (int i = 5; i < 11; i++)
                        if (availableSections.contains(_sections[i]))
                          SettingsSectionTile(
                            icon: _sections[i]['icon'] as IconData,
                            iconColor: _sections[i]['color'] as Color,
                            title: _sections[i]['title'] as String,
                            isAdminOnly: _sections[i]['adminOnly'] as bool,
                            onTap: () {
                              setState(() {
                                _selectedIndex =
                                    availableSections.indexOf(_sections[i]);
                                _showMobileDetail = true;
                              });
                            },
                          ),
                    ],
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
                      child: Text('SUPPORT',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                              letterSpacing: 1.2)),
                    ),
                    if (availableSections.contains(_sections[11]))
                      SettingsSectionTile(
                        icon: _sections[11]['icon'] as IconData,
                        iconColor: _sections[11]['color'] as Color,
                        title: _sections[11]['title'] as String,
                        isAdminOnly: _sections[11]['adminOnly'] as bool,
                        onTap: () {
                          setState(() {
                            _selectedIndex =
                                availableSections.indexOf(_sections[11]);
                            _showMobileDetail = true;
                          });
                        },
                      ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ResponsiveLayout(
      mobileBody: buildMobileLayout(),
      tabletBody: buildDesktopLayout(),
      desktopBody: buildDesktopLayout(),
    );
  }
}
