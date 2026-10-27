import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/shared/features/auth/presentation/providers/auth_provider.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_ai_logo.dart';

class MobileMoreMenuScreen extends ConsumerWidget {
  const MobileMoreMenuScreen({super.key});

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 24, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, {IconData? icon, Widget? customIcon, required String title, required String route}) {
    final theme = Theme.of(context);
    return ListTile(
      leading: customIcon ?? Icon(icon, color: theme.primaryColor, size: 24),
      title: Text(
        title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
      onTap: () => context.go(route),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenant = ref.watch(tenantProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('More'),
        centerTitle: false,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: ListView(
        children: [
          _buildSectionHeader(context, 'ACADEMICS'),
          _buildMenuItem(context, icon: Icons.menu_book, title: 'Classes', route: '/classes'),
          _buildMenuItem(context, icon: Icons.book_outlined, title: 'Academics', route: '/academics'),
          _buildMenuItem(context, icon: Icons.fact_check_outlined, title: 'Attendance', route: '/attendance'),
          _buildMenuItem(context, icon: Icons.assignment_outlined, title: 'Assignments', route: '/assignments'),
          _buildMenuItem(context, icon: Icons.military_tech_outlined, title: 'Grades', route: '/grades'),

          const Divider(height: 1),
          _buildSectionHeader(context, 'OPERATIONS'),
          _buildMenuItem(context, icon: Icons.account_balance_wallet_outlined, title: 'Payments', route: '/payments'),
          _buildMenuItem(context, icon: Icons.campaign_outlined, title: 'Announcements', route: '/announcements'),
          _buildMenuItem(context, icon: Icons.calendar_today_outlined, title: 'Calendar', route: '/calendar'),

          const Divider(height: 1),
          _buildSectionHeader(context, 'INSIGHTS & SYSTEM'),
          _buildMenuItem(context, icon: Icons.bar_chart_outlined, title: 'Reports', route: '/reports'),
          _buildMenuItem(context, icon: Icons.folder_outlined, title: 'Documents', route: '/documents'),
          _buildMenuItem(context, icon: Icons.support_agent_outlined, title: 'Student Support', route: '/support'),
          _buildMenuItem(context, icon: Icons.settings_outlined, title: 'Settings', route: '/settings'),

          const Divider(height: 1),
          _buildSectionHeader(context, '${tenant.name.toUpperCase()} AI'),
          _buildMenuItem(
            context,
            customIcon: TenantAiLogo(
              logoPath: tenant.branding.logo,
              primaryColor: tenant.branding.primaryColor,
              accentColor: tenant.branding.accentColor,
              size: 24,
              showBadge: false,
            ),
            title: '${tenant.name} AI',
            route: '/maya-ai',
          ),
          
          const Divider(height: 1),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton.icon(
              onPressed: () {
                final router = GoRouter.of(context);
                ref.read(authProvider.notifier).logout();
                router.go('/login');
              },
              icon: const Icon(Icons.logout_rounded, color: Colors.white),
              label: const Text('Sign Out', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
