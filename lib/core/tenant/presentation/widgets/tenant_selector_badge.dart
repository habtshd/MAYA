import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_branding_logo.dart';
import 'package:maya_flutter/shared/features/auth/presentation/providers/auth_provider.dart';

class TenantSelectorBadge extends ConsumerWidget {
  final bool compact;

  const TenantSelectorBadge({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenant = ref.watch(tenantProvider);
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final isSuperAdmin = user?.isSuperAdmin ?? true; // allow switching in demo/testing mode
    final theme = Theme.of(context);

    if (compact) {
      return InkWell(
        onTap: isSuperAdmin ? () => _showTenantSwitcher(context, ref) : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: tenant.branding.primaryColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: tenant.branding.primaryColor.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TenantBrandingLogo(tenant: tenant, size: 20, iconSize: 12),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  tenant.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: tenant.branding.primaryColor,
                  ),
                ),
              ),
              if (isSuperAdmin) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.unfold_more,
                  size: 14,
                  color: tenant.branding.primaryColor,
                ),
              ],
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: isSuperAdmin ? () => _showTenantSwitcher(context, ref) : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: theme.dividerColor.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TenantBrandingLogo(tenant: tenant, size: 24, iconSize: 14),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tenant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    tenant.schoolType.replaceAll('_', ' ').toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (isSuperAdmin) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.swap_horiz,
                size: 16,
                color: theme.textTheme.bodySmall?.color,
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showTenantSwitcher(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Consumer(
          builder: (context, ref, _) {
            final activeTenant = ref.watch(tenantProvider);
            final orgsAsync = ref.watch(organizationsListProvider);

            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Select Active School',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Switch organization context across the platform',
                                style: TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      orgsAsync.when(
                        data: (orgs) {
                          return Column(
                            children: orgs.map((org) {
                              final isSelected = org.id == activeTenant.id;
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? org.branding.primaryColor.withValues(alpha: 0.08)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? org.branding.primaryColor
                                        : Colors.grey.withValues(alpha: 0.2),
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: ListTile(
                                  leading: TenantBrandingLogo(tenant: org, size: 36),
                                  title: Text(
                                    org.name,
                                    style: TextStyle(
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${org.schoolType.replaceAll('_', ' ')} · ${org.status.toUpperCase()}',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  trailing: isSelected
                                      ? Icon(Icons.check_circle, color: org.branding.primaryColor)
                                      : const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                                  onTap: () async {
                                    Navigator.of(ctx).pop();
                                    await ref.read(tenantProvider.notifier).switchTenant(org.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Switched to ${org.name}'),
                                          backgroundColor: org.branding.primaryColor,
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              );
                            }).toList(),
                          );
                        },
                        loading: () => const Center(child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        )),
                        error: (err, _) => Text('Error loading schools: $err'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton.icon(
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              context.go('/tenants');
                            },
                            icon: const Icon(Icons.settings_outlined, size: 16),
                            label: const Text('Admin Panel / Manage Schools'),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              context.go('/tenants/create');
                            },
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Add School'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
