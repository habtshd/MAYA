import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/shared/features/auth/presentation/providers/auth_provider.dart';

void showAdminProfileDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => const AdminProfileDialog(),
  );
}

class AdminProfileDialog extends ConsumerWidget {
  const AdminProfileDialog({super.key});

  Widget _buildOptionTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: theme.textTheme.titleMedium?.color,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: theme.dividerColor.withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    void showFeedback(String option) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Navigating to $option...'),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      backgroundColor: theme.scaffoldBackgroundColor,
      elevation: 12,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. Top Profile Banner Card (Simple & clean)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFDB8750).withValues(alpha: 0.12),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(22)),
                border: Border(
                  bottom: BorderSide(
                      color: theme.dividerColor.withValues(alpha: 0.12)),
                ),
              ),
              child: Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDB8750),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFDB8750)
                                  .withValues(alpha: 0.4),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            'A',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 1,
                        bottom: 1,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: theme.scaffoldBackgroundColor, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Administrator',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: theme.textTheme.titleLarge?.color,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDB8750)
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Super Admin',
                                style: TextStyle(
                                  color: Color(0xFFDB8750),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'admin@mayaschool.edu',
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.textTheme.bodyMedium?.color
                                ?.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 2. Standard Options List (Single, simple titles only)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: theme.dividerColor.withValues(alpha: 0.12)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    children: [
                      _buildOptionTile(
                        context,
                        icon: Icons.manage_accounts_outlined,
                        color: const Color(0xFF3B82F6),
                        title: 'Account Settings',
                        onTap: () => showFeedback('Account Settings'),
                      ),
                      Divider(
                          height: 1,
                          color: theme.dividerColor.withValues(alpha: 0.1)),
                      _buildOptionTile(
                        context,
                        icon: Icons.admin_panel_settings_outlined,
                        color: const Color(0xFFDB8750),
                        title: 'Role Permissions',
                        onTap: () => showFeedback('Role Permissions'),
                      ),
                      Divider(
                          height: 1,
                          color: theme.dividerColor.withValues(alpha: 0.1)),
                      _buildOptionTile(
                        context,
                        icon: Icons.lock_outline_rounded,
                        color: Colors.green,
                        title: 'Security & MFA',
                        onTap: () => showFeedback('Security & MFA'),
                      ),
                      Divider(
                          height: 1,
                          color: theme.dividerColor.withValues(alpha: 0.1)),
                      _buildOptionTile(
                        context,
                        icon: Icons.language_outlined,
                        color: const Color(0xFF803B83),
                        title: 'Language & Region',
                        onTap: () => showFeedback('Language & Region'),
                      ),
                      Divider(
                          height: 1,
                          color: theme.dividerColor.withValues(alpha: 0.1)),
                      _buildOptionTile(
                        context,
                        icon: Icons.notifications_active_outlined,
                        color: const Color(0xFFDB8750),
                        title: 'Notifications',
                        onTap: () => showFeedback('Notifications'),
                      ),
                      Divider(
                          height: 1,
                          color: theme.dividerColor.withValues(alpha: 0.1)),
                      _buildOptionTile(
                        context,
                        icon: Icons.history_outlined,
                        color: const Color(0xFF6366F1),
                        title: 'Audit Logs',
                        onTap: () => showFeedback('Audit Logs'),
                      ),
                      Divider(
                          height: 1,
                          color: theme.dividerColor.withValues(alpha: 0.1)),
                      _buildOptionTile(
                        context,
                        icon: Icons.help_outline_rounded,
                        color: const Color(0xFF3B82F6),
                        title: 'Help & Support',
                        onTap: () => showFeedback('Help & Support'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 3. Footer Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: theme.cardColor.withValues(alpha: 0.5),
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(22)),
                border: Border(
                  top: BorderSide(
                      color: theme.dividerColor.withValues(alpha: 0.12)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => showFeedback('Switch Role'),
                    icon: const Icon(Icons.swap_horiz_outlined, size: 18),
                    label: const Text('Switch Role',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.textTheme.bodyLarge?.color
                          ?.withValues(alpha: 0.8),
                    ),
                  ),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          final router = GoRouter.of(context);
                          Navigator.pop(context);
                          ref.read(authProvider.notifier).logout();
                          router.go('/login');
                        },
                        icon: const Icon(Icons.logout_rounded,
                            size: 18, color: Colors.redAccent),
                        label: const Text('Sign Out',
                            style: TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold)),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDB8750),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 9),
                        ),
                        child: const Text('Close',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
