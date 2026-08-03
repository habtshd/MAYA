import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/shared/features/auth/presentation/providers/auth_provider.dart';
import 'package:maya_flutter/shared/menu/sidebar_config.dart';

class PortalSidebar extends ConsumerStatefulWidget {
  const PortalSidebar({super.key});

  @override
  ConsumerState<PortalSidebar> createState() => _PortalSidebarState();
}

class _PortalSidebarState extends ConsumerState<PortalSidebar> {
  Widget _buildNavItem(
    BuildContext context, {
    IconData? icon,
    Widget? customIcon,
    required String title,
    required String route,
    required bool isActive,
  }) {
    final theme = Theme.of(context);
    const activeColor = Color(0xFFDB8750);
    final color = isActive
        ? activeColor
        : theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.85);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: isActive
          ? BoxDecoration(
              color: activeColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: activeColor.withValues(alpha: 0.3)),
            )
          : BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: customIcon ?? Icon(icon, color: color, size: 18),
          title: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            ),
            child: Text(title),
          ),
          minLeadingWidth: 20,
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          onTap: () {
            if (Scaffold.of(context).hasDrawer) {
              Navigator.pop(context); // Close drawer on mobile
            }
            context.go(route);
          },
        ),
      ),
    );
  }

  Widget _buildExpandableSection(
    BuildContext context, {
    required SidebarSection section,
    required String? bestMatchRoute,
  }) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 8),
          child: Row(
            children: [
              Icon(section.icon, size: 20, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7)),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  section.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 8),
          child: Column(
            children: section.items.map((item) {
              bool isActive = item.route == bestMatchRoute;
              return _buildNavItem(
                context,
                title: item.title,
                route: item.route,
                icon: item.icon ?? Icons.circle_outlined,
                customIcon: item.customIcon,
                isActive: isActive,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    String currentRoute = '/';
    try {
      currentRoute = GoRouterState.of(context).uri.toString();
    } catch (_) {}

    final authState = ref.watch(authProvider);
    final userRole = authState.user?.role ?? 'admin'; // default to admin if null
    final menuSections = portalMenus[userRole] ?? portalMenus['admin']!;

    String? globalBestMatchRoute;
    int maxMatchLength = -1;
    for (var section in menuSections) {
      for (var item in section.items) {
        if (currentRoute == item.route || (item.route != '/' && currentRoute.startsWith('${item.route}/'))) {
          if (item.route.length > maxMatchLength) {
            maxMatchLength = item.route.length;
            globalBestMatchRoute = item.route;
          }
        }
      }
    }

    final theme = Theme.of(context);

    return Container(
      color: theme.cardColor,
      width: 260,
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 32, bottom: 20, right: 20),
            child: Row(
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.school, color: theme.primaryColor, size: 20);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Maya',
                          style: TextStyle(
                              color: theme.textTheme.bodyLarge?.color,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      Text('${userRole.toUpperCase()} PORTAL',
                          style: TextStyle(
                              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                              fontSize: 9,
                              letterSpacing: 0.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final section in menuSections)
                  _buildExpandableSection(context, section: section, bestMatchRoute: globalBestMatchRoute),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              border: Border(
                  top: BorderSide(
                      color: theme.dividerColor.withValues(alpha: 0.2))),
            ),
            child: Row(
              children: [
                Text('Academic year ',
                    style: TextStyle(
                        color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                        fontSize: 11)),
                Text('2025 / 26',
                    style: TextStyle(
                        color: theme.textTheme.bodyMedium?.color,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
                Text(' • Term 2',
                    style: TextStyle(
                        color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                        fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
