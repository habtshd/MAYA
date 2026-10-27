import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/shared/features/auth/presentation/providers/auth_provider.dart';
import 'package:maya_flutter/shared/menu/sidebar_config.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';
import 'package:maya_flutter/core/tenant/services/feature_service.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_branding_logo.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_ai_logo.dart';
import 'package:maya_flutter/core/tenant/models/organization_model.dart';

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
    required Color primaryColor,
    required Color secondaryColor,
  }) {
    final activeColor = secondaryColor;
    final color = isActive ? activeColor : secondaryColor.withValues(alpha: 0.75);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: isActive
          ? BoxDecoration(
              color: secondaryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: secondaryColor.withValues(alpha: 0.22)),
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
              fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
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
    required Color primaryColor,
    required Color secondaryColor,
    required Organization tenant,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 8),
          child: Row(
            children: [
              Icon(section.icon, size: 20, color: secondaryColor.withValues(alpha: 0.8)),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  section.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: secondaryColor,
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
              Widget? effectiveIcon = item.customIcon;
              if (item.route == '/maya-ai') {
                effectiveIcon = TenantAiLogo(
                  logoPath: tenant.branding.logo,
                  primaryColor: primaryColor,
                  accentColor: tenant.branding.accentColor,
                  size: 20,
                  showBadge: false,
                );
              }
              return _buildNavItem(
                context,
                title: item.route == '/maya-ai' ? '${tenant.name} AI' : item.title,
                route: item.route,
                icon: item.icon ?? Icons.circle_outlined,
                customIcon: effectiveIcon,
                isActive: isActive,
                primaryColor: primaryColor,
                secondaryColor: secondaryColor,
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
    final userRole = authState.user?.role ?? 'admin';
    final tenant = ref.watch(tenantProvider);
    final featureService = ref.watch(featureServiceProvider);

    final rawSections = portalMenus[userRole] ?? portalMenus['admin']!;

    // Dynamic Module Filtering: filter items and sections based on tenant feature config
    final List<SidebarSection> menuSections = [];
    for (final sec in rawSections) {
      final allowedItems = sec.items.where((item) {
        return featureService.isRouteAllowed(tenant.features, item.route);
      }).toList();

      if (allowedItems.isNotEmpty) {
        menuSections.add(
          SidebarSection(
            title: sec.title,
            icon: sec.icon,
            items: allowedItems,
          ),
        );
      }
    }

    // Platform school administration for admin/super_admin roles
    if (userRole == 'admin' || userRole == 'super_admin') {
      menuSections.add(
        const SidebarSection(
          title: 'Platform Administration',
          icon: Icons.hub_outlined,
          items: [
            SidebarItem(
              title: 'Schools & Tenants',
              route: '/tenants',
              icon: Icons.domain,
            ),
          ],
        ),
      );
    }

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

    final primary = tenant.branding.primaryColor;
    final secondary = tenant.branding.secondaryColor;

    Color sidebarBg = const Color(0xFFE4F0EE); // Default Maya soft sage green
    Color borderColor = const Color(0xFFD2E3E0);

    if (tenant.branding.sidebarBackgroundColor.isNotEmpty) {
      try {
        String clean = tenant.branding.sidebarBackgroundColor.replaceAll('#', '').trim();
        if (clean.length == 6) clean = 'ff$clean';
        sidebarBg = Color(int.parse(clean, radix: 16));
      } catch (_) {}
    } else {
      switch (tenant.branding.sidebarStyle) {
        case 'brand_tinted':
          sidebarBg = primary.withValues(alpha: 0.08);
          borderColor = primary.withValues(alpha: 0.18);
          break;
        case 'dark_contrast':
          sidebarBg = const Color(0xFF1E293B);
          borderColor = const Color(0xFF334155);
          break;
        case 'pure_white':
          sidebarBg = Colors.white;
          borderColor = const Color(0xFFE2E8F0);
          break;
        case 'sage':
        default:
          sidebarBg = const Color(0xFFE4F0EE);
          borderColor = const Color(0xFFD2E3E0);
          break;
      }
    }

    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: sidebarBg,
        border: Border(
          right: BorderSide(
            color: borderColor,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Header: Dynamic Institution Logo and Name
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 32, bottom: 20, right: 20),
            child: Row(
              children: [
                TenantBrandingLogo(tenant: tenant, size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tenant.name,
                        style: TextStyle(
                          color: secondary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${userRole.toUpperCase()} PORTAL',
                        style: TextStyle(
                          color: secondary.withValues(alpha: 0.8),
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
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
                  _buildExpandableSection(
                    context,
                    section: section,
                    bestMatchRoute: globalBestMatchRoute,
                    primaryColor: primary,
                    secondaryColor: secondary,
                    tenant: tenant,
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // Footer (Configurable)
          if (tenant.branding.showAcademicYearFooter)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: borderColor,
                  ),
                ),
              ),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Text(
                      'Academic year ',
                      style: TextStyle(
                        color: Color(0xFF52796F),
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      '2025 / 26',
                      style: TextStyle(
                        color: Color(0xFF1B4332),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      ' • Term 2',
                      style: TextStyle(
                        color: Color(0xFF52796F),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
