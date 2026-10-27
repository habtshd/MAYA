import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/tenant/models/organization_model.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';
import 'package:maya_flutter/core/tenant/services/organization_service.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_branding_logo.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/free_move_color_board.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_selector_badge.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_ai_logo.dart';

class TenantManagementScreen extends ConsumerStatefulWidget {
  const TenantManagementScreen({super.key});

  @override
  ConsumerState<TenantManagementScreen> createState() => _TenantManagementScreenState();
}

class _TenantManagementScreenState extends ConsumerState<TenantManagementScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final activeTenant = ref.watch(tenantProvider);
    final orgsAsync = ref.watch(organizationsListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'International School Management Platform',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Centralized Multi-Tenant School Administration & Client Onboarding',
                            style: TextStyle(
                              fontSize: 13,
                              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const TenantSelectorBadge(),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () => context.go('/tenants/create'),
                          icon: const Icon(Icons.add_business_outlined, size: 18),
                          label: const Text('Onboard New School'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Platform Overview Cards
                orgsAsync.when(
                  data: (orgs) {
                    final total = orgs.length;
                    final active = orgs.where((o) => o.isActive).length;
                    return Row(
                      children: [
                        _buildStatCard(
                          context,
                          title: 'Configured Schools',
                          value: '$total',
                          subtitle: 'Multi-tenant client instances',
                          icon: Icons.domain,
                          color: theme.primaryColor,
                        ),
                        const SizedBox(width: 16),
                        _buildStatCard(
                          context,
                          title: 'Active Tenants',
                          value: '$active',
                          subtitle: 'Running live environments',
                          icon: Icons.check_circle_outline,
                          color: const Color(0xFF16A34A),
                        ),
                        const SizedBox(width: 16),
                        _buildStatCard(
                          context,
                          title: 'Core Platform Engine',
                          value: 'Single Codebase',
                          subtitle: 'Zero code duplication',
                          icon: Icons.layers_outlined,
                          color: const Color(0xFF0284C7),
                        ),
                        const SizedBox(width: 16),
                        _buildStatCard(
                          context,
                          title: 'Default Institution',
                          value: 'Maya International',
                          subtitle: 'Preserved original tenant',
                          icon: Icons.school_outlined,
                          color: const Color(0xFFCD7F32),
                        ),
                      ],
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text('Error loading stats: $e'),
                ),
                const SizedBox(height: 28),

                // Search & Filters
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                        decoration: InputDecoration(
                          hintText: 'Search schools by name, location, or school type...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          filled: true,
                          fillColor: theme.cardColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: theme.dividerColor.withValues(alpha: 0.15)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: theme.dividerColor.withValues(alpha: 0.15)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // School Cards Grid
                orgsAsync.when(
                  data: (orgs) {
                    final filtered = orgs.where((o) {
                      if (_searchQuery.isEmpty) return true;
                      return o.name.toLowerCase().contains(_searchQuery) ||
                          o.address.toLowerCase().contains(_searchQuery) ||
                          o.schoolType.toLowerCase().contains(_searchQuery);
                    }).toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Text(
                            'No schools found matching "$_searchQuery".',
                            style: const TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                      );
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 460,
                        mainAxisExtent: 320,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final org = filtered[index];
                        final isCurrentActive = org.id == activeTenant.id;
                        return _buildSchoolCard(context, org, isCurrentActive);
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Text('Error loading organizations: $err'),
                ),
                const SizedBox(height: 40),

                // Audit Log Section
                _buildAuditLogSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSchoolCard(BuildContext context, Organization org, bool isCurrentActive) {
    final theme = Theme.of(context);
    final primary = org.branding.primaryColor;
    final secondary = org.branding.secondaryColor;
    final accent = org.branding.accentColor;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrentActive ? primary : theme.dividerColor.withValues(alpha: 0.15),
          width: isCurrentActive ? 2 : 1,
        ),
        boxShadow: [
          if (isCurrentActive)
            BoxShadow(
              color: primary.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top: Logo & Status
            Row(
              children: [
                TenantBrandingLogo(tenant: org, size: 48),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              org.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isCurrentActive)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'ACTIVE NOW',
                                style: TextStyle(
                                  color: primary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${org.schoolType.replaceAll('_', ' ').toUpperCase()} · ${org.currency}',
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Address & Contact
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 14, color: primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    org.address.isNotEmpty ? org.address : 'Address not specified',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.email_outlined, size: 14, color: primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    org.email.isNotEmpty ? org.email : 'No email',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Palette preview & module indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text('Palette: ', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    _buildColorDot(primary, 'Primary'),
                    const SizedBox(width: 4),
                    _buildColorDot(secondary, 'Secondary'),
                    const SizedBox(width: 4),
                    _buildColorDot(accent, 'Accent'),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: org.isActive
                        ? const Color(0xFF16A34A).withValues(alpha: 0.1)
                        : Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    org.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: org.isActive ? const Color(0xFF16A34A) : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),

            // Actions
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: !isCurrentActive
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            style: TextButton.styleFrom(foregroundColor: primary),
                            onPressed: () async {
                              await ref.read(tenantProvider.notifier).switchTenant(org.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Switched to ${org.name}'),
                                    backgroundColor: org.branding.primaryColor,
                                  ),
                                );
                              }
                            },
                            icon: Icon(Icons.swap_horiz, size: 16, color: primary),
                            label: const Text('Switch Context', overflow: TextOverflow.ellipsis),
                          ),
                        )
                      : Text(
                          'Current Active Institution',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: primary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Tooltip(
                      message: 'Configure ${org.name}',
                      child: InkWell(
                        onTap: () => _showEditDialog(context, org),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: primary.withValues(alpha: 0.25)),
                          ),
                          child: Icon(Icons.tune, size: 18, color: primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: Icon(
                        org.isActive ? Icons.toggle_on : Icons.toggle_off,
                        color: org.isActive ? const Color(0xFF16A34A) : Colors.grey,
                        size: 24,
                      ),
                      tooltip: org.isActive ? 'Deactivate School' : 'Activate School',
                      onPressed: () async {
                        await ref
                            .read(organizationServiceProvider)
                            .toggleOrganizationStatus(org.id);
                        ref.invalidate(organizationsListProvider);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorDot(Color color, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuditLogSection(BuildContext context) {
    final theme = Theme.of(context);
    final audits = ref.watch(organizationServiceProvider).getAuditLogs();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.history_edu, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Administrative Multi-Tenant Audit Log',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Text(
                '${audits.length} events recorded',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (audits.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No administrative actions recorded yet.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: audits.take(6).length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final log = audits[index];
                return ListTile(
                  dense: true,
                  leading: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.security, size: 16, color: theme.primaryColor),
                  ),
                  title: Text(
                    '${log.action} · ${log.organizationName}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  subtitle: Text(
                    '${log.details} by ${log.actorName}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Text(
                    '${log.timestamp.hour.toString().padLeft(2, '0')}:${log.timestamp.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, Organization org) {
    final nameCtrl = TextEditingController(text: org.name);
    final logoCtrl = TextEditingController(text: org.branding.logo);
    final aiLogoCtrl = TextEditingController(text: org.branding.aiLogo);
    final pColorCtrl = TextEditingController(text: org.branding.primaryColorHex);
    final sColorCtrl = TextEditingController(text: org.branding.secondaryColorHex);
    final aColorCtrl = TextEditingController(text: org.branding.accentColorHex);
    final headerHexCtrl = TextEditingController(text: org.branding.headerBackgroundColor);
    final sidebarHexCtrl = TextEditingController(text: org.branding.sidebarBackgroundColor);
    final buttonColorCtrl = TextEditingController(text: org.branding.buttonColorHex);
    final buttonTextColorCtrl = TextEditingController(text: org.branding.buttonTextColorHex);
    final textColorCtrl = TextEditingController(text: org.branding.textColorHex);
    final iconColorCtrl = TextEditingController(text: org.branding.iconColorHex);

    String sidebarStyle = org.branding.sidebarStyle;
    bool showAcademicYearFooter = org.branding.showAcademicYearFooter;
    bool showAiButtonInHeader = org.branding.showAiButtonInHeader;

    // Portals & Modules:
    bool students = org.features.students;
    bool teachers = org.features.teachers;
    bool parents = org.features.parents;
    bool attendance = org.features.attendance;
    bool assignments = org.features.assignments;
    bool exams = org.features.exams;
    bool timetable = org.features.timetable;
    bool payments = org.features.payments;
    bool finance = org.features.finance;
    bool lib = org.features.library;
    bool transport = org.features.transportation;
    bool hostel = org.features.hostel;
    bool canteen = org.features.canteen;
    bool labs = org.features.laboratories;
    bool announcements = org.features.announcements;
    bool ai = org.features.aiAssistant;

    Color parseColor(String hex, Color fallback) {
      try {
        String clean = hex.replaceAll('#', '').trim();
        if (clean.length == 6) clean = 'ff$clean';
        return Color(int.parse(clean, radix: 16));
      } catch (_) {
        return fallback;
      }
    }

    Color getRoleColor(int role) {
      switch (role) {
        case 0:
          return parseColor(headerHexCtrl.text, Colors.white);
        case 1:
          return parseColor(sidebarHexCtrl.text, const Color(0xFFE4F0EE));
        case 2:
          return parseColor(buttonColorCtrl.text, parseColor(pColorCtrl.text, const Color(0xFFCD7F32)));
        case 3:
          return parseColor(buttonTextColorCtrl.text, Colors.white);
        case 4:
          return parseColor(textColorCtrl.text, const Color(0xFF0F172A));
        case 5:
          return parseColor(iconColorCtrl.text, parseColor(pColorCtrl.text, const Color(0xFFCD7F32)));
        case 6:
          return parseColor(pColorCtrl.text, const Color(0xFFCD7F32));
        case 7:
          return parseColor(sColorCtrl.text, const Color(0xFF1B4332));
        case 8:
        default:
          return parseColor(aColorCtrl.text, const Color(0xFFE58D52));
      }
    }

    void setRoleColor(int role, String newHex) {
      switch (role) {
        case 0:
          headerHexCtrl.text = newHex;
          break;
        case 1:
          sidebarHexCtrl.text = newHex;
          break;
        case 2:
          buttonColorCtrl.text = newHex;
          break;
        case 3:
          buttonTextColorCtrl.text = newHex;
          break;
        case 4:
          textColorCtrl.text = newHex;
          break;
        case 5:
          iconColorCtrl.text = newHex;
          break;
        case 6:
          pColorCtrl.text = newHex;
          break;
        case 7:
          sColorCtrl.text = newHex;
          break;
        case 8:
          aColorCtrl.text = newHex;
          break;
      }
    }

    int selectedColorRole = 0;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDlgState) {
            final activePrimary = parseColor(pColorCtrl.text, org.branding.primaryColor);

            Future<void> pickLogoFile() async {
              try {
                final result = await FilePicker.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: ['png', 'jpg', 'jpeg', 'webp', 'svg'],
                  withData: true,
                );
                if (result != null && result.files.isNotEmpty) {
                  final file = result.files.first;
                  if (file.bytes != null) {
                    final ext = (file.extension ?? 'png').toLowerCase();
                    final mime = ext == 'jpg' ? 'jpeg' : ext;
                    final base64Str = base64Encode(file.bytes!);
                    setDlgState(() {
                      logoCtrl.text = 'data:image/$mime;base64,$base64Str';
                    });
                  }
                }
              } catch (e) {
                debugPrint('File picker error: $e');
              }
            }

            Future<void> pickAiLogoFile() async {
              try {
                final result = await FilePicker.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: ['png', 'jpg', 'jpeg', 'webp', 'svg'],
                  withData: true,
                );
                if (result != null && result.files.isNotEmpty) {
                  final file = result.files.first;
                  if (file.bytes != null) {
                    final ext = (file.extension ?? 'png').toLowerCase();
                    final mime = ext == 'jpg' ? 'jpeg' : ext;
                    final base64Str = base64Encode(file.bytes!);
                    setDlgState(() {
                      aiLogoCtrl.text = 'data:image/$mime;base64,$base64Str';
                    });
                  }
                }
              } catch (e) {
                debugPrint('AI Logo file picker error: $e');
              }
            }

            return Dialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              elevation: 12,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                width: 720,
                height: 690,
                child: DefaultTabController(
                  length: 4,
                  child: Column(
                    children: [
                      // Dialog Title / Header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(28, 22, 20, 16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: TenantBrandingLogo(tenant: org, size: 36),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Configure ${org.name}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F172A),
                                      letterSpacing: -0.3,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Multi-Tenant Branding & Feature Configuration',
                                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: 20),
                              tooltip: 'Close',
                              style: IconButton.styleFrom(
                                backgroundColor: const Color(0xFFF1F5F9),
                                foregroundColor: const Color(0xFF475569),
                              ),
                              onPressed: () => Navigator.of(ctx).pop(),
                            ),
                          ],
                        ),
                      ),
                      // Modern Pill Segmented Tab Bar
                      Container(
                        margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: TabBar(
                          labelColor: activePrimary,
                          unselectedLabelColor: const Color(0xFF64748B),
                          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                          indicator: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          dividerColor: Colors.transparent,
                          tabs: const [
                            Tab(icon: Icon(Icons.image_outlined, size: 16), text: 'Logo & Info'),
                            Tab(icon: Icon(Icons.palette_outlined, size: 16), text: 'Colors'),
                            Tab(icon: Icon(Icons.view_sidebar_outlined, size: 16), text: 'Sidebar & Header'),
                            Tab(icon: Icon(Icons.dashboard_customize_outlined, size: 16), text: 'The Portals'),
                          ],
                        ),
                      ),
                      // TabBarView Content Area
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
                          child: TabBarView(
                            children: [
                              // TAB 1: LOGO & IDENTITY
                              SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'School Full Name',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: nameCtrl,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF0F172A),
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Enter school or campus name...',
                                        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                                        prefixIcon: const Icon(Icons.school_outlined, size: 20, color: Color(0xFF94A3B8)),
                                        filled: true,
                                        fillColor: const Color(0xFFF8FAFC),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide(color: activePrimary, width: 1.5),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Row(
                                      children: [
                                        const Text(
                                          'School Logo / Crest',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF1E293B),
                                          ),
                                        ),
                                        const Spacer(),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: activePrimary.withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'Active Brand Asset',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: activePrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Import a custom image file (PNG, JPG, WebP, SVG) or specify an image URL:',
                                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                    ),
                                    const SizedBox(height: 12),
                                    // Primary File Import / Upload Card
                                    InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: pickLogoFile,
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 180),
                                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                        decoration: BoxDecoration(
                                          color: logoCtrl.text.startsWith('data:image/')
                                              ? activePrimary.withOpacity(0.04)
                                              : const Color(0xFFF8FAFC),
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(
                                            color: logoCtrl.text.startsWith('data:image/')
                                                ? activePrimary
                                                : const Color(0xFFCBD5E1),
                                            width: logoCtrl.text.startsWith('data:image/') ? 2 : 1.2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.02),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 48,
                                              height: 48,
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(12),
                                                border: Border.all(color: const Color(0xFFE2E8F0)),
                                              ),
                                              padding: const EdgeInsets.all(4),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(8),
                                                child: logoCtrl.text.startsWith('data:image/')
                                                    ? _buildLogoPreview(logoCtrl.text)
                                                    : Icon(Icons.cloud_upload_outlined, size: 26, color: activePrimary),
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Text(
                                                        logoCtrl.text.startsWith('data:image/')
                                                            ? 'Imported Device Logo'
                                                            : 'Import File from Device',
                                                        style: const TextStyle(
                                                          fontSize: 13,
                                                          fontWeight: FontWeight.w700,
                                                          color: Color(0xFF0F172A),
                                                        ),
                                                      ),
                                                      if (logoCtrl.text.startsWith('data:image/')) ...[
                                                        const SizedBox(width: 8),
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                          decoration: BoxDecoration(
                                                            color: Colors.green.shade50,
                                                            borderRadius: BorderRadius.circular(6),
                                                            border: Border.all(color: Colors.green.shade300),
                                                          ),
                                                          child: Text(
                                                            'Loaded',
                                                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green.shade700),
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    logoCtrl.text.startsWith('data:image/')
                                                        ? 'Custom file loaded. Click to select another.'
                                                        : 'Click to browse PNG, JPG, WebP, or SVG from your computer',
                                                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: activePrimary,
                                                foregroundColor: Colors.white,
                                                elevation: 0,
                                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                              ),
                                              icon: const Icon(Icons.file_upload_outlined, size: 16),
                                              label: Text(
                                                logoCtrl.text.startsWith('data:image/') ? 'Change File' : 'Import File',
                                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                              ),
                                              onPressed: pickLogoFile,
                                            ),
                                            if (logoCtrl.text.startsWith('data:image/')) ...[
                                              const SizedBox(width: 8),
                                              IconButton(
                                                tooltip: 'Reset to default logo',
                                                icon: const Icon(Icons.refresh_rounded, size: 20, color: Color(0xFF64748B)),
                                                style: IconButton.styleFrom(
                                                  backgroundColor: const Color(0xFFF1F5F9),
                                                  padding: const EdgeInsets.all(8),
                                                ),
                                                onPressed: () {
                                                  setDlgState(() {
                                                    logoCtrl.text = 'assets/images/logo.png';
                                                  });
                                                },
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    // Custom Logo Input Card
                                    Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 42,
                                            height: 42,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(10),
                                              border: Border.all(color: const Color(0xFFE2E8F0)),
                                            ),
                                            padding: const EdgeInsets.all(3),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(7),
                                              child: _buildLogoPreview(logoCtrl.text),
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: TextField(
                                              controller: logoCtrl,
                                              style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                                              decoration: InputDecoration(
                                                isDense: true,
                                                labelText: 'Logo Asset Path or Image URL',
                                                labelStyle: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                                hintText: 'assets/images/logo.png or https://...',
                                                hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                                                prefixIcon: const Icon(Icons.link_rounded, size: 18, color: Color(0xFF94A3B8)),
                                                suffixIcon: IconButton(
                                                  tooltip: 'Import image from file',
                                                  icon: const Icon(Icons.folder_open_rounded, size: 20, color: Color(0xFF64748B)),
                                                  onPressed: pickLogoFile,
                                                ),
                                                filled: true,
                                                fillColor: Colors.white,
                                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(10),
                                                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                                ),
                                                enabledBorder: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(10),
                                                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                                ),
                                                focusedBorder: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(10),
                                                  borderSide: BorderSide(color: activePrimary, width: 1.5),
                                                ),
                                              ),
                                              onChanged: (_) => setDlgState(() {}),
                                            ),
                                          ),
                                                                                  ],
                                      ),
                                    ),
                                    const SizedBox(height: 14),

                                    // AI Assistant Logo / Avatar
                                    const SizedBox(height: 20),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Flexible(
                                          child: Text(
                                            'AI Assistant Logo & Avatar',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF1E293B),
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: activePrimary.withValues(alpha: 0.08),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            aiLogoCtrl.text.isNotEmpty ? 'Custom AI Logo' : 'Auto-derived',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: activePrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Import a custom AI avatar (PNG, JPG, SVG) or leave empty to auto-derive from the school logo:',
                                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                    ),
                                    const SizedBox(height: 12),
                                    // AI Logo Import Card
                                    InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: pickAiLogoFile,
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 180),
                                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                        decoration: BoxDecoration(
                                          color: aiLogoCtrl.text.isNotEmpty
                                              ? activePrimary.withValues(alpha: 0.04)
                                              : const Color(0xFFF8FAFC),
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(
                                            color: aiLogoCtrl.text.isNotEmpty
                                                ? activePrimary
                                                : const Color(0xFFCBD5E1),
                                            width: aiLogoCtrl.text.isNotEmpty ? 2 : 1.2,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            TenantAiLogo(
                                              logoPath: aiLogoCtrl.text.isNotEmpty ? aiLogoCtrl.text : logoCtrl.text,
                                              primaryColor: activePrimary,
                                              accentColor: parseColor(aColorCtrl.text, const Color(0xFFE58D52)),
                                              size: 46,
                                              showBadge: true,
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Flexible(
                                                        child: Text(
                                                          aiLogoCtrl.text.isNotEmpty
                                                              ? 'Custom AI Logo Active'
                                                              : 'Inheriting from School Logo',
                                                          style: const TextStyle(
                                                            fontSize: 13,
                                                            fontWeight: FontWeight.w700,
                                                            color: Color(0xFF0F172A),
                                                          ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                      ),
                                                      if (aiLogoCtrl.text.isNotEmpty) ...[
                                                        const SizedBox(width: 8),
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                          decoration: BoxDecoration(
                                                            color: Colors.green.shade50,
                                                            borderRadius: BorderRadius.circular(6),
                                                            border: Border.all(color: Colors.green.shade300),
                                                          ),
                                                          child: Text(
                                                            'Customized',
                                                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green.shade700),
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    aiLogoCtrl.text.isNotEmpty
                                                        ? 'Custom file loaded. Click to select another.'
                                                        : 'Click to import PNG, JPG, WebP, or SVG from your device',
                                                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: activePrimary,
                                                foregroundColor: Colors.white,
                                                elevation: 0,
                                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                              ),
                                              icon: const Icon(Icons.file_upload_outlined, size: 16),
                                              label: Text(
                                                aiLogoCtrl.text.isNotEmpty ? 'Change File' : 'Import AI Logo',
                                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                              ),
                                              onPressed: pickAiLogoFile,
                                            ),
                                            if (aiLogoCtrl.text.isNotEmpty) ...[
                                              const SizedBox(width: 8),
                                              IconButton(
                                                tooltip: 'Reset to auto-derive from School Logo',
                                                icon: const Icon(Icons.refresh_rounded, size: 20, color: Color(0xFF64748B)),
                                                style: IconButton.styleFrom(
                                                  backgroundColor: const Color(0xFFF1F5F9),
                                                  padding: const EdgeInsets.all(8),
                                                ),
                                                onPressed: () {
                                                  setDlgState(() {
                                                    aiLogoCtrl.text = '';
                                                  });
                                                },
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    // AI Logo Input Card
                                    Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 42,
                                            height: 42,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(10),
                                              border: Border.all(color: const Color(0xFFE2E8F0)),
                                            ),
                                            padding: const EdgeInsets.all(3),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(7),
                                              child: _buildLogoPreview(aiLogoCtrl.text.isNotEmpty ? aiLogoCtrl.text : logoCtrl.text),
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: TextField(
                                              controller: aiLogoCtrl,
                                              style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                                              decoration: InputDecoration(
                                                isDense: true,
                                                labelText: 'AI Logo Asset Path or Image URL (leave empty to derive)',
                                                labelStyle: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                                hintText: 'assets/images/mayaai_logo.png or https://...',
                                                hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                                                prefixIcon: const Icon(Icons.auto_awesome_outlined, size: 18, color: Color(0xFF94A3B8)),
                                                suffixIcon: IconButton(
                                                  tooltip: 'Import image from file',
                                                  icon: const Icon(Icons.folder_open_rounded, size: 20, color: Color(0xFF64748B)),
                                                  onPressed: pickAiLogoFile,
                                                ),
                                                filled: true,
                                                fillColor: Colors.white,
                                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(10),
                                                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                                ),
                                                enabledBorder: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(10),
                                                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                                ),
                                                focusedBorder: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(10),
                                                  borderSide: BorderSide(color: activePrimary, width: 1.5),
                                                ),
                                              ),
                                              onChanged: (_) => setDlgState(() {}),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

// TAB 2: BRAND COLORS - SIMPLE & MODERN COLOR BOARD
                              SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Text(
                                          'Brand Palette & Visual Elements Studio',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF0F172A),
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                        const Spacer(),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: getRoleColor(selectedColorRole).withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            selectedColorRole == 0
                                                ? 'Header Color Active'
                                                : selectedColorRole == 1
                                                    ? 'Sidebar Color Active'
                                                    : selectedColorRole == 2
                                                        ? 'Button Background Active'
                                                        : selectedColorRole == 3
                                                            ? 'Button Text Active'
                                                            : selectedColorRole == 4
                                                                ? 'Text Color Active'
                                                                : selectedColorRole == 5
                                                                    ? 'Icon Color Active'
                                                                    : selectedColorRole == 6
                                                                        ? 'Primary Brand Active'
                                                                        : selectedColorRole == 7
                                                                            ? 'Secondary Brand Active'
                                                                            : 'Accent Color Active',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: getRoleColor(selectedColorRole),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Select an interface element role, then adjust freely using the palette board:',
                                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                    ),
                                    const SizedBox(height: 14),

                                    // Visual Element Role Selector Chips
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        _buildStudioRoleChipInDialog(
                                          role: 0,
                                          label: 'Header Color',
                                          icon: Icons.web_asset_rounded,
                                          isSelected: selectedColorRole == 0,
                                          color: getRoleColor(0),
                                          onTap: () => setDlgState(() => selectedColorRole = 0),
                                        ),
                                        _buildStudioRoleChipInDialog(
                                          role: 1,
                                          label: 'Sidebar ("Suder") Color',
                                          icon: Icons.view_sidebar_rounded,
                                          isSelected: selectedColorRole == 1,
                                          color: getRoleColor(1),
                                          onTap: () => setDlgState(() => selectedColorRole = 1),
                                        ),
                                        _buildStudioRoleChipInDialog(
                                          role: 2,
                                          label: 'Button Background',
                                          icon: Icons.smart_button_rounded,
                                          isSelected: selectedColorRole == 2,
                                          color: getRoleColor(2),
                                          onTap: () => setDlgState(() => selectedColorRole = 2),
                                        ),
                                        _buildStudioRoleChipInDialog(
                                          role: 3,
                                          label: 'Button Text',
                                          icon: Icons.text_fields_rounded,
                                          isSelected: selectedColorRole == 3,
                                          color: getRoleColor(3),
                                          onTap: () => setDlgState(() => selectedColorRole = 3),
                                        ),
                                        _buildStudioRoleChipInDialog(
                                          role: 4,
                                          label: 'Main Text',
                                          icon: Icons.title_rounded,
                                          isSelected: selectedColorRole == 4,
                                          color: getRoleColor(4),
                                          onTap: () => setDlgState(() => selectedColorRole = 4),
                                        ),
                                        _buildStudioRoleChipInDialog(
                                          role: 5,
                                          label: 'Icon Colors',
                                          icon: Icons.palette_outlined,
                                          isSelected: selectedColorRole == 5,
                                          color: getRoleColor(5),
                                          onTap: () => setDlgState(() => selectedColorRole = 5),
                                        ),
                                        _buildStudioRoleChipInDialog(
                                          role: 6,
                                          label: 'Primary Brand',
                                          icon: Icons.circle,
                                          isSelected: selectedColorRole == 6,
                                          color: getRoleColor(6),
                                          onTap: () => setDlgState(() => selectedColorRole = 6),
                                        ),
                                        _buildStudioRoleChipInDialog(
                                          role: 7,
                                          label: 'Secondary Brand',
                                          icon: Icons.circle_outlined,
                                          isSelected: selectedColorRole == 7,
                                          color: getRoleColor(7),
                                          onTap: () => setDlgState(() => selectedColorRole = 7),
                                        ),
                                        _buildStudioRoleChipInDialog(
                                          role: 8,
                                          label: 'Accent Color',
                                          icon: Icons.auto_awesome,
                                          isSelected: selectedColorRole == 8,
                                          color: getRoleColor(8),
                                          onTap: () => setDlgState(() => selectedColorRole = 8),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),

                                    // Free-Moving Color Board
                                    FreeMoveColorBoard(
                                      key: ValueKey(selectedColorRole),
                                      initialColor: getRoleColor(selectedColorRole),
                                      onColorChanged: (newColor) {},
                                      onHexChanged: (newHex) {
                                        setDlgState(() {
                                          setRoleColor(selectedColorRole, newHex);
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 14),

                                    // Live UI Mockup Preview
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Row(
                                          children: [
                                            Icon(Icons.visibility_outlined, size: 18, color: getRoleColor(6)),
                                            const SizedBox(width: 8),
                                            const Text(
                                              'Live Elements Preview:',
                                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                                            ),
                                            const SizedBox(width: 14),
                                            // Header Bar preview
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: getRoleColor(0),
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: const Color(0xFFE2E8F0)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.dashboard_rounded, size: 13, color: getRoleColor(5)),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    'Header Bar',
                                                    style: TextStyle(color: getRoleColor(4), fontSize: 11, fontWeight: FontWeight.bold),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            // Sidebar preview
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: getRoleColor(1),
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: const Color(0xFFCBD5E1)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.view_sidebar_rounded, size: 13, color: getRoleColor(5)),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    'Sidebar Nav',
                                                    style: TextStyle(color: getRoleColor(4), fontSize: 11, fontWeight: FontWeight.w600),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            // Action Button preview
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: getRoleColor(2),
                                                borderRadius: BorderRadius.circular(8),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: getRoleColor(2).withValues(alpha: 0.25),
                                                    blurRadius: 4,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.touch_app_rounded, size: 13, color: getRoleColor(3)),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    'Action Button',
                                                    style: TextStyle(color: getRoleColor(3), fontSize: 11, fontWeight: FontWeight.bold),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            // Branded Icons preview
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF8FAFC),
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: const Color(0xFFE2E8F0)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.school_rounded, size: 13, color: getRoleColor(5)),
                                                  const SizedBox(width: 4),
                                                  Icon(Icons.stars_rounded, size: 13, color: getRoleColor(8)),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    'Icon Color',
                                                    style: TextStyle(
                                                      color: getRoleColor(5),
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // TAB 3: SIDEBAR & HEADER
                              SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Sidebar Theme Style', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1E293B))),
                                    const SizedBox(height: 4),
                                    const Text('Select appearance tone for the main navigation drawer:', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: [
                                        _buildSidebarChoiceCard('Sage Green (Classic)', const Color(0xFFE4F0EE), sidebarStyle == 'sage', () {
                                          setDlgState(() => sidebarStyle = 'sage');
                                        }, activePrimary),
                                        _buildSidebarChoiceCard('Brand Tinted', activePrimary, sidebarStyle == 'brand_tinted', () {
                                          setDlgState(() => sidebarStyle = 'brand_tinted');
                                        }, activePrimary),
                                        _buildSidebarChoiceCard('Dark Contrast', const Color(0xFF1E293B), sidebarStyle == 'dark_contrast', () {
                                          setDlgState(() => sidebarStyle = 'dark_contrast');
                                        }, activePrimary),
                                        _buildSidebarChoiceCard('Pure White', Colors.white, sidebarStyle == 'pure_white', () {
                                          setDlgState(() => sidebarStyle = 'pure_white');
                                        }, activePrimary),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    TextField(
                                      controller: sidebarHexCtrl,
                                      style: const TextStyle(fontSize: 13),
                                      decoration: InputDecoration(
                                        labelText: 'Custom Sidebar ("Suder") Background Hex (Optional)',
                                        labelStyle: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                        hintText: 'e.g. #E4F0EE or #1E293B',
                                        prefixIcon: const Icon(Icons.colorize_outlined, size: 18, color: Color(0xFF94A3B8)),
                                        filled: true,
                                        fillColor: const Color(0xFFF8FAFC),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: activePrimary, width: 1.5)),
                                        isDense: true,
                                      ),
                                      onChanged: (_) => setDlgState(() {}),
                                    ),
                                    const SizedBox(height: 12),
                                    TextField(
                                      controller: headerHexCtrl,
                                      style: const TextStyle(fontSize: 13),
                                      decoration: InputDecoration(
                                        labelText: 'Custom Header Background Hex (Optional)',
                                        labelStyle: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                        hintText: 'e.g. #FFFFFF or #0F172A',
                                        prefixIcon: const Icon(Icons.web_asset_rounded, size: 18, color: Color(0xFF94A3B8)),
                                        filled: true,
                                        fillColor: const Color(0xFFF8FAFC),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: activePrimary, width: 1.5)),
                                        isDense: true,
                                      ),
                                      onChanged: (_) => setDlgState(() {}),
                                    ),
                                    const SizedBox(height: 16),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: Column(
                                        children: [
                                          SwitchListTile(
                                            activeColor: activePrimary,
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                                            title: const Text('Show Academic Year & Term Footer', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
                                            subtitle: const Text('Displays "Academic year 2025/26 • Term 2" at the bottom of the sidebar', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                                            value: showAcademicYearFooter,
                                            onChanged: (v) => setDlgState(() => showAcademicYearFooter = v),
                                          ),
                                          const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFE2E8F0)),
                                          SwitchListTile(
                                            activeColor: activePrimary,
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                                            title: const Text('Show MayaAI / Floating Assistant Button', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
                                            subtitle: const Text('Displays quick AI sparkle assistance in top portal header', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                                            value: showAiButtonInHeader,
                                            onChanged: (v) => setDlgState(() => showAiButtonInHeader = v),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // TAB 4: THE PORTALS & MODULES
                              SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildPortalCategoryHeader('Academic & People Portals', Icons.school_outlined),
                                    _buildPortalSwitchCard([
                                      _PortalSwitchItem('Student Portal & Admissions', 'Manage enrolments, student profiles & records', students, (v) => setDlgState(() => students = v), activePrimary),
                                      _PortalSwitchItem('Teacher & Faculty Portal', 'Gradebook, schedule and teacher management', teachers, (v) => setDlgState(() => teachers = v), activePrimary),
                                      _PortalSwitchItem('Parents Portal', 'Parent communication and student progress feed', parents, (v) => setDlgState(() => parents = v), activePrimary),
                                      _PortalSwitchItem('Attendance Tracking', 'Daily roll call, absence alerts and statistics', attendance, (v) => setDlgState(() => attendance = v), activePrimary),
                                      _PortalSwitchItem('Assignments & Homework', 'Class coursework distribution and submissions', assignments, (v) => setDlgState(() => assignments = v), activePrimary),
                                      _PortalSwitchItem('Exams & Assessments', 'Test schedules, marksheets, report cards', exams, (v) => setDlgState(() => exams = v), activePrimary),
                                      _PortalSwitchItem('Timetable & Schedules', 'Interactive classroom period scheduler', timetable, (v) => setDlgState(() => timetable = v), activePrimary),
                                    ]),
                                    const SizedBox(height: 16),
                                    _buildPortalCategoryHeader('Financial & Billing', Icons.account_balance_wallet_outlined),
                                    _buildPortalSwitchCard([
                                      _PortalSwitchItem('Fees, Invoices & Payments', 'Tuition billing, online pay and receipts', payments, (v) => setDlgState(() => payments = v), activePrimary),
                                      _PortalSwitchItem('Finance & Payroll', 'Staff payroll, expenses and fiscal audits', finance, (v) => setDlgState(() => finance = v), activePrimary),
                                    ]),
                                    const SizedBox(height: 16),
                                    _buildPortalCategoryHeader('Campus Facilities & Services', Icons.business_outlined),
                                    _buildPortalSwitchCard([
                                      _PortalSwitchItem('Transportation & Bus Fleets', 'Route mapping, bus driver assignments', transport, (v) => setDlgState(() => transport = v), activePrimary),
                                      _PortalSwitchItem('Library & Circulation', 'Book catalogs, borrowing and ISBN registry', lib, (v) => setDlgState(() => lib = v), activePrimary),
                                      _PortalSwitchItem('Hostel / Boarding', 'Room allocations, dorm warden logs', hostel, (v) => setDlgState(() => hostel = v), activePrimary),
                                      _PortalSwitchItem('Canteen / Meal Plans', 'Cafeteria menus, dietary accounts', canteen, (v) => setDlgState(() => canteen = v), activePrimary),
                                      _PortalSwitchItem('Science & Computer Labs', 'Lab equipment bookings and workstations', labs, (v) => setDlgState(() => labs = v), activePrimary),
                                    ]),
                                    const SizedBox(height: 16),
                                    _buildPortalCategoryHeader('Intelligence & Communication', Icons.auto_awesome_outlined),
                                    _buildPortalSwitchCard([
                                      _PortalSwitchItem('MayaAI / School AI Assistant', 'Natural language student query assistant', ai, (v) => setDlgState(() => ai = v), activePrimary),
                                      _PortalSwitchItem('Campus Announcements', 'Broadcast news, circulars & SMS notifications', announcements, (v) => setDlgState(() => announcements = v), activePrimary),
                                    ]),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Dialog Footer Actions
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8FAFC),
                          border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                                side: const BorderSide(color: Color(0xFFCBD5E1)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                            ),
                            const SizedBox(width: 12),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: activePrimary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                              ),
                              icon: const Icon(Icons.check_rounded, size: 16),
                              label: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              onPressed: () async {
                                final updatedBranding = org.branding.copyWith(
                                  logo: logoCtrl.text.trim(),
                                  aiLogo: aiLogoCtrl.text.trim(),
                                  primaryColorHex: pColorCtrl.text.trim(),
                                  secondaryColorHex: sColorCtrl.text.trim(),
                                  accentColorHex: aColorCtrl.text.trim(),
                                  headerBackgroundColor: headerHexCtrl.text.trim(),
                                  sidebarStyle: sidebarStyle,
                                  sidebarBackgroundColor: sidebarHexCtrl.text.trim(),
                                  buttonColorHex: buttonColorCtrl.text.trim(),
                                  buttonTextColorHex: buttonTextColorCtrl.text.trim(),
                                  textColorHex: textColorCtrl.text.trim(),
                                  iconColorHex: iconColorCtrl.text.trim(),
                                  showAcademicYearFooter: showAcademicYearFooter,
                                  showAiButtonInHeader: showAiButtonInHeader,
                                );

                                final updatedFeatures = org.features.copyWith(
                                  students: students,
                                  teachers: teachers,
                                  parents: parents,
                                  attendance: attendance,
                                  assignments: assignments,
                                  exams: exams,
                                  timetable: timetable,
                                  payments: payments,
                                  finance: finance,
                                  library: lib,
                                  transportation: transport,
                                  hostel: hostel,
                                  canteen: canteen,
                                  laboratories: labs,
                                  announcements: announcements,
                                  aiAssistant: ai,
                                );

                                final updated = org.copyWith(
                                  name: nameCtrl.text.trim(),
                                  logo: logoCtrl.text.trim(),
                                  primaryColor: pColorCtrl.text.trim(),
                                  secondaryColor: sColorCtrl.text.trim(),
                                  accentColor: aColorCtrl.text.trim(),
                                  branding: updatedBranding,
                                  features: updatedFeatures,
                                );

                                await ref.read(organizationServiceProvider).updateOrganization(updated);
                                await ref.read(tenantProvider.notifier).updateTenant(updated);
                                ref.invalidate(organizationsListProvider);

                                if (context.mounted) {
                                  Navigator.of(ctx).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Updated configuration for ${updated.name}'),
                                      backgroundColor: updated.branding.primaryColor,
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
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

  Widget _buildStudioRoleChipInDialog({
    required int role,
    required String label,
    required IconData icon,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.12) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFCBD5E1),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
            const SizedBox(width: 7),
            Icon(icon, size: 14, color: isSelected ? color : const Color(0xFF475569)),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? color : const Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarChoiceCard(String label, Color swatch, bool isSelected, VoidCallback onTap, Color activePrimary) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? activePrimary.withOpacity(0.04) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? activePrimary : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: swatch,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF475569),
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Icon(Icons.check_circle_rounded, size: 16, color: activePrimary),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPortalCategoryHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF64748B)),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF475569),
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortalSwitchCard(List<_PortalSwitchItem> items) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFE2E8F0)),
            SwitchListTile(
              activeColor: items[i].activePrimary,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              title: Text(
                items[i].title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
              ),
              subtitle: Text(
                items[i].subtitle,
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              value: items[i].value,
              onChanged: items[i].onChanged,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLogoPreview(String logoPath) {
    if (logoPath.isEmpty) {
      return const Icon(Icons.school_outlined, size: 20);
    }
    if (logoPath.startsWith('data:image/')) {
      try {
        final commaIdx = logoPath.indexOf(',');
        if (commaIdx != -1) {
          final bytes = base64Decode(logoPath.substring(commaIdx + 1));
          return Image.memory(bytes, fit: BoxFit.cover);
        }
      } catch (_) {}
    }
    if (logoPath.startsWith('http://') || logoPath.startsWith('https://')) {
      return Image.network(
        logoPath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined, size: 20),
      );
    }
    return Image.asset(
      logoPath,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined, size: 20),
    );
  }
}

class _PortalSwitchItem {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activePrimary;

  const _PortalSwitchItem(this.title, this.subtitle, this.value, this.onChanged, this.activePrimary);
}