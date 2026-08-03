import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/shared/features/auth/presentation/providers/auth_provider.dart';
class StudentSettingsScreen extends ConsumerStatefulWidget {
  const StudentSettingsScreen({super.key});

  @override
  ConsumerState<StudentSettingsScreen> createState() => _StudentSettingsScreenState();
}

class _StudentSettingsScreenState extends ConsumerState<StudentSettingsScreen> {
  bool _pushNotifications = true;
  bool _emailAlerts = false;
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: theme.cardColor,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader(theme, 'Account'),
          _buildSettingsTile(
            theme,
            icon: Icons.person_outline,
            title: 'Personal Information',
            onTap: () {},
          ),
          _buildSettingsTile(
            theme,
            icon: Icons.lock_outline,
            title: 'Change Password',
            onTap: () {},
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(theme, 'Notifications'),
          _buildSwitchTile(
            theme,
            icon: Icons.notifications_active_outlined,
            title: 'Push Notifications',
            value: _pushNotifications,
            onChanged: (val) => setState(() => _pushNotifications = val),
          ),
          _buildSwitchTile(
            theme,
            icon: Icons.email_outlined,
            title: 'Email Alerts',
            value: _emailAlerts,
            onChanged: (val) => setState(() => _emailAlerts = val),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(theme, 'Appearance'),
          _buildSettingsTile(
            theme,
            icon: _darkMode ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            title: 'Dark Mode',
            trailing: Switch(
              value: _darkMode,
              activeThumbColor: const Color(0xFFDB8750),
              onChanged: (val) {
                setState(() => _darkMode = val);
              },
            ),
            onTap: () {
              setState(() => _darkMode = !_darkMode);
            },
          ),
          const SizedBox(height: 32),
          Center(
            child: OutlinedButton.icon(
              onPressed: () {
                final router = GoRouter.of(context);
                ref.read(authProvider.notifier).logout();
                router.go('/login');
              },
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              label: const Text('Log Out', style: TextStyle(color: Colors.redAccent)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.redAccent),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsTile(ThemeData theme, {required IconData icon, required String title, Widget? trailing, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFDB8750)),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: theme.textTheme.bodyLarge?.color,
          ),
        ),
        trailing: trailing ?? Icon(Icons.chevron_right, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.3)),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildSwitchTile(ThemeData theme, {required IconData icon, required String title, required bool value, required ValueChanged<bool> onChanged}) {
    return _buildSettingsTile(
      theme,
      icon: icon,
      title: title,
      trailing: Switch(
        value: value,
        activeThumbColor: const Color(0xFFDB8750),
        onChanged: onChanged,
      ),
      onTap: () => onChanged(!value),
    );
  }
}
