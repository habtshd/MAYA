import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/shared/widgets/premium_ai_button.dart';
import 'package:maya_flutter/core/theme/theme_provider.dart';
import 'package:maya_flutter/shared/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:maya_flutter/core/presentation/widgets/admin_profile_dialog.dart';
import 'package:maya_flutter/portal/menu/sidebar/admin_sidebar.dart';

class AppShell extends ConsumerWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    try {
      final String location = GoRouterState.of(context).uri.toString();
      if (location == '/') return 0;
      if (location.startsWith('/students')) return 1;
      if (location.startsWith('/messages')) return 2;
      return 3; // Map all other routes to 'More'
    } catch (_) {
      return 0;
    }
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/students');
        break;
      case 2:
        context.go('/messages');
        break;
      case 3:
        context.go('/more');
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system && theme.brightness == Brightness.dark);

    return Scaffold(
      appBar: isDesktop
          ? null
          : AppBar(
              title: const Text('Maya',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              actions: [
                IconButton(
                  onPressed: () =>
                      ref.read(themeProvider.notifier).toggleTheme(),
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    size: 20,
                    color: isDark
                        ? const Color(0xFFE58D52)
                        : const Color(0xFF803B83),
                  ),
                  tooltip:
                      isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                ),
                const NotificationBell(),
                Padding(
                  padding: const EdgeInsets.only(right: 12.0, left: 4.0),
                  child: InkWell(
                    onTap: () => showAdminProfileDialog(context),
                    borderRadius: BorderRadius.circular(20),
                    child: const CircleAvatar(
                      radius: 14,
                      backgroundColor: Color(0xFF803B83),
                      child: Text(
                        'A',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: isDesktop
          ? null
          : BottomNavigationBar(
              items: const <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_rounded),
                  activeIcon:
                      Icon(Icons.grid_view_rounded, color: Color(0xFFDB8750)),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline_rounded),
                  activeIcon: Icon(Icons.person_outline_rounded,
                      color: Color(0xFFDB8750)),
                  label: 'People',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.chat_outlined),
                  activeIcon:
                      Icon(Icons.chat_outlined, color: Color(0xFFDB8750)),
                  label: 'Messages',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.menu_rounded),
                  activeIcon:
                      Icon(Icons.menu_rounded, color: Color(0xFFDB8750)),
                  label: 'More',
                ),
              ],
              currentIndex: _calculateSelectedIndex(context),
              selectedItemColor: const Color(0xFFDB8750),
              unselectedItemColor: Colors.grey,
              onTap: (index) => _onItemTapped(index, context),
              type: BottomNavigationBarType.fixed,
              backgroundColor: theme.cardColor,
            ),
      floatingActionButton: PremiumAiFloatingButton(
        onTap: () => _showMayaAiGlobalPopup(context),
      ),
      body: isDesktop
          ? Row(
              children: [
                const AdminSidebar(),
                Expanded(child: child),
              ],
            )
          : child,
    );
  }

  void _showMayaAiGlobalPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final isDark = theme.brightness == Brightness.dark;
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580, maxHeight: 600),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF3B82F6).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: Transform.translate(
                            offset: const Offset(0, 5.0),
                            child: Transform.scale(
                              scale: 2.8,
                              child: Image.asset(
                                'assets/images/mayaai_logo.png',
                                width: 28,
                                height: 28,
                                filterQuality: FilterQuality.high,
                                isAntiAlias: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('MayaAI System Assistant',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: theme.textTheme.bodyLarge?.color)),
                            Text('Global Diagnostic & Action Engine',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: theme.textTheme.bodySmall?.color
                                        ?.withValues(alpha: 0.7))),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E2430)
                          : const Color(0xFFF0F5FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color:
                              const Color(0xFF3B82F6).withValues(alpha: 0.3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.tips_and_updates_outlined,
                            color: Color(0xFF3B82F6), size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'MayaAI continuously monitors live data across all 7 school intelligence modules.',
                            style: TextStyle(fontSize: 13, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Quick System Diagnostics',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.bodyLarge?.color)),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      children: [
                        _buildPopupDiagnosticTile(
                          ctx,
                          query: 'Grade 6 Mathematics Performance Shift',
                          finding:
                              'Average decreased by 12% compared to Term 1 assessments.',
                          action:
                              'Schedule curriculum review and assign after-school support tutors.',
                          severity: 'critical',
                        ),
                        _buildPopupDiagnosticTile(
                          ctx,
                          query: 'Staff Coverage & Absenteeism Alert',
                          finding:
                              '2 Primary school teachers currently on medical leave.',
                          action:
                              'Floater coverage active; zero classroom disruption detected.',
                          severity: 'info',
                        ),
                        _buildPopupDiagnosticTile(
                          ctx,
                          query: 'Overdue Tuition Accounts (\$12,450)',
                          finding:
                              '3 accounts over 30 days past due requiring automated notice.',
                          action:
                              'Send friendly automated Parent Portal notification and SMS reminder.',
                          severity: 'warning',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    onSubmitted: (val) {
                      if (val.trim().isNotEmpty) {
                        Navigator.of(ctx).pop();
                        context.go('/maya-ai?section=chat');
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Ask MayaAI a question about school data...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.send, color: Color(0xFFE58D52)),
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          context.go('/maya-ai?section=chat');
                        },
                      ),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('Open Full MayaAI Command Center',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDB8750),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        context.go('/maya-ai');
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPopupDiagnosticTile(BuildContext context,
      {required String query,
      required String finding,
      required String action,
      required String severity}) {
    final theme = Theme.of(context);
    final color = severity == 'critical'
        ? Colors.red
        : severity == 'warning'
            ? const Color(0xFFE58D52)
            : const Color(0xFF3B82F6);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                severity == 'critical'
                    ? Icons.error_outline
                    : severity == 'warning'
                        ? Icons.warning_amber_rounded
                        : Icons.lightbulb_outline,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(query,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: theme.textTheme.bodyLarge?.color)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(finding,
              style: TextStyle(
                  fontSize: 12,
                  color: theme.textTheme.bodySmall?.color
                      ?.withValues(alpha: 0.85))),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text('💡 Action: $action',
                    style: TextStyle(
                        fontSize: 11,
                        color: color,
                        fontWeight: FontWeight.w600)),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go('/maya-ai?section=insights');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                ),
                child: const Text('Execute', style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


