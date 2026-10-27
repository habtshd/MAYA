import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/portal/admin/home/presentation/providers/dashboard_provider.dart';
import 'package:maya_flutter/portal/admin/home/data/models/dashboard_model.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/core/theme/theme_provider.dart';
import 'package:maya_flutter/portal/admin/home/notifications/presentation/widgets/notification_bell.dart';
import 'package:maya_flutter/core/presentation/widgets/admin_profile_dialog.dart';
import 'package:maya_flutter/shared/widgets/maya_button.dart';
import 'package:maya_flutter/portal/admin/home/presentation/widgets/dashboard_charts.dart';
import 'package:maya_flutter/portal/admin/home/presentation/widgets/dashboard_pulse_sections.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_selector_badge.dart';
import 'package:maya_flutter/core/tenant/presentation/widgets/tenant_ai_logo.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  final int initialTab;
  const AdminDashboardScreen({super.key, this.initialTab = 0});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _selectedTab =
      0; // 0: School Health, 1: Academic, 2: People, 3: mayaAI, 4: Safeguarding, 5: Inclusion, 6: Finance, 7: Operations
  String? _selectedAiQuery;
  bool _kpiExpandedMobile = false;
  bool _alertsExpandedMobile = false;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  @override
  void didUpdateWidget(AdminDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      setState(() => _selectedTab = widget.initialTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardProvider);

    if (state.isLoading && state.data == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.data == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(state.error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.read(dashboardProvider.notifier).fetchData(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final data = state.data;
    if (data == null) return const SizedBox();

    final colors = Theme.of(context).extension<MayaColors>()!;
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () => ref.read(dashboardProvider.notifier).fetchData(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Page Header with Role Hierarchy & Emergency Mode
                _buildHeaderAndQuickActions(context, theme, colors, data),
                const SizedBox(height: 20),

                // 2. Top 8 Executive KPI Cards (Executive Overview)
                _buildTopKpiCards(context, data, colors),
                const SizedBox(height: 20),

                // 3. 8-Tab Intelligence Switcher (placed under the KPI cards)
                _buildIntelligenceSwitcher(context, theme, colors),
                const SizedBox(height: 24),

                // 4. Tab Content Body
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: KeyedSubtree(
                    key: ValueKey<int>(_selectedTab),
                    child:
                        _buildSelectedTabContent(context, data, colors, theme),
                  ),
                ),
                const SizedBox(height: 24),
                DashboardPulseSections(data: data),
                const SizedBox(
                    height:
                        180), // Extra space to clear the giant floating action button
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Section 1: Header, Role Hierarchy & Quick Actions Bar ---
  Widget _buildHeaderAndQuickActions(BuildContext context, ThemeData theme,
      MayaColors colors, DashboardData data) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system && theme.brightness == Brightness.dark);
    final isDesktop = MediaQuery.of(context).size.width >= 900;
    final tenant = ref.watch(tenantProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, Admin',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${tenant.name} · Dashboard Overview',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textTheme.bodySmall?.color
                          ?.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (isDesktop) ...[
              const SizedBox(width: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const TenantSelectorBadge(),
                  const SizedBox(width: 10),
                  // 1. Light/Dark Mode Icon
                  IconButton(
                    onPressed: () =>
                        ref.read(themeProvider.notifier).toggleTheme(),
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 22,
                      color: isDark
                          ? const Color(0xFFE58D52)
                          : const Color(0xFF803B83),
                    ),
                    tooltip:
                        isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                    style: IconButton.styleFrom(
                      backgroundColor: theme.cardColor,
                      padding: const EdgeInsets.all(10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // 2. Notifications
                  Container(
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const NotificationBell(),
                  ),
                  const SizedBox(width: 12),
                  // 3. Profile
                  InkWell(
                    onTap: () => showAdminProfileDialog(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: theme.dividerColor.withValues(alpha: 0.15)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircleAvatar(
                            radius: 16,
                            backgroundColor: Color(0xFF803B83),
                            child: Text(
                              'A',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Admin',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: theme.textTheme.bodyLarge?.color,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down,
                              size: 16, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        // Quick Actions Bar
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildQuickActionChip(
                  context,
                  Icons.person_add_outlined,
                  '+ Add Student',
                  AppTheme.primaryColor,
                  () => context.go('/students')),
              _buildQuickActionChip(context, Icons.badge_outlined,
                  '+ Add Teacher', Colors.green, () => context.go('/teachers')),
              _buildQuickActionChip(context, Icons.how_to_reg_outlined,
                  '+ View Admissions Waitlist', AppTheme.primaryColor, () {}),
              _buildQuickActionChip(
                  context,
                  Icons.apartment,
                  '+ Hostel Management',
                  Colors.purple,
                  () => context.go('/hostels')),
              _buildQuickActionChip(
                  context,
                  Icons.gavel,
                  '+ Discipline Tracking',
                  Colors.red,
                  () => context.go('/discipline')),
              _buildQuickActionChip(context, Icons.assignment, '+ Formal Exams',
                  Colors.orange, () => context.go('/exams')),
              _buildQuickActionChip(
                  context,
                  Icons.restaurant,
                  '+ Canteen & Meals',
                  Colors.teal,
                  () => context.go('/canteen')),
              _buildQuickActionChip(
                  context,
                  Icons.how_to_reg,
                  '+ Visitor Kiosk',
                  Colors.blueGrey,
                  () => context.go('/visitors')),
              _buildQuickActionChip(context, Icons.school, '+ Alumni Directory',
                  Colors.indigo, () => context.go('/alumni')),
              _buildQuickActionChip(context, Icons.campaign_outlined,
                  '+ Create Announcement', AppTheme.primaryColor, () {}),
              _buildQuickActionChip(context, Icons.warning_amber_rounded,
                  '+ Trigger Emergency Broadcast', Colors.redAccent, () {}),
              _buildQuickActionChip(context, Icons.flight_takeoff_outlined,
                  '+ Approve Excursion', AppTheme.primaryColor, () {}),
              _buildQuickActionChip(
                  context,
                  Icons.event_note_outlined,
                  '+ Create Schedule',
                  AppTheme.primaryColor,
                  () => context.go('/calendar')),
              _buildQuickActionChip(
                  context,
                  Icons.payments_outlined,
                  '+ Record Payment',
                  AppTheme.primaryColor,
                  () => context.go('/payments')),
              _buildQuickActionChip(
                  context,
                  Icons.send_outlined,
                  '+ Send Message',
                  AppTheme.primaryColor,
                  () => context.go('/messaging')),
              _buildQuickActionChip(
                  context,
                  Icons.folder_outlined,
                  '+ Document Center',
                  Colors.brown,
                  () => context.go('/documents')),
              _buildQuickActionChip(
                  context,
                  Icons.directions_bus_outlined,
                  '+ Transport Management',
                  Colors.amber.shade700,
                  () => context.go('/transport')),
              _buildQuickActionChip(
                  context,
                  Icons.analytics_outlined,
                  '+ Generate Report',
                  Colors.cyan,
                  () => context.go('/reports')),
              _buildQuickActionChip(
                  context,
                  Icons.support_agent_outlined,
                  '+ Support Tickets',
                  Colors.deepOrange,
                  () => context.go('/support')),
              _buildQuickActionChip(
                  context,
                  Icons.settings_outlined,
                  '+ System Settings',
                  Colors.blueGrey,
                  () => context.go('/settings')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionChip(BuildContext context, IconData icon,
      String label, Color color, VoidCallback onTap) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final displayColor = isDark ? Color.lerp(color, Colors.white, 0.3)! : color;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Material(
        color: displayColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: displayColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: displayColor),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: displayColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Section 2: MayaAI Assistant Banner ---
  Widget _buildMayaAiBanner(BuildContext context, ThemeData theme,
      MayaColors colors, DashboardData data) {
    final tenant = ref.watch(tenantProvider);
    final primary = tenant.branding.primaryColor;
    final isDark = theme.brightness == Brightness.dark;
    final aiCardBg = isDark ? const Color(0xFF1E2430) : const Color(0xFFF0F5FF);
    final aiBorder = primary.withValues(alpha: 0.3);

    final selectedRec = data.mayaAiRecommendations.firstWhere(
      (r) => r.query == _selectedAiQuery,
      orElse: () => data.mayaAiRecommendations.first,
    );

    return MayaFadeSlideIn(
      delay: const Duration(milliseconds: 50),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: aiCardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: aiBorder, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: primary.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _MayaAnimatedLogo(
                      child: TenantAiLogo(
                        logoPath: tenant.branding.logo,
                        primaryColor: tenant.branding.primaryColor,
                        accentColor: tenant.branding.accentColor,
                        size: 88,
                        showBadge: true,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${tenant.name} AI Assistant — Real-Time School Intelligence',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: primary),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Select a query below to instantly analyze real database metrics.',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: data.mayaAiRecommendations.map((rec) {
                    final isSelected = (_selectedAiQuery ??
                            data.mayaAiRecommendations.first.query) ==
                        rec.query;
                    return ChoiceChip(
                      label: Text(rec.query,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal)),
                      selected: isSelected,
                      selectedColor: AppTheme.primaryColor,
                      labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : theme.textTheme.bodyMedium?.color),
                      backgroundColor: theme.cardColor,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      onSelected: (val) {
                        if (val) setState(() => _selectedAiQuery = rec.query);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selectedRec.severity == 'critical'
                          ? Colors.red.withValues(alpha: 0.4)
                          : selectedRec.severity == 'warning'
                              ? AppTheme.primaryColor.withValues(alpha: 0.4)
                              : AppTheme.primaryColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            selectedRec.severity == 'critical'
                                ? Icons.error_outline
                                : selectedRec.severity == 'warning'
                                    ? Icons.warning_amber_rounded
                                    : Icons.lightbulb_outline,
                            color: selectedRec.severity == 'critical'
                                ? Colors.red
                                : selectedRec.severity == 'warning'
                                    ? AppTheme.primaryColor
                                    : AppTheme.primaryColor,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              selectedRec.finding,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const SizedBox(width: 34),
                          Expanded(
                            child: Text(
                              '💡 Recommended Action: ${selectedRec.recommendedAction}',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: theme.textTheme.bodyMedium?.color
                                      ?.withValues(alpha: 0.8)),
                            ),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  selectedRec.severity == 'critical'
                                      ? Colors.red
                                      : AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Execute Action',
                                style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Section 3: 7-Tab Intelligence Switcher ---
  Widget _buildIntelligenceSwitcher(
      BuildContext context, ThemeData theme, MayaColors colors) {
    final tabs = [
      {'icon': Icons.dashboard, 'label': 'Command Center'},
      {'icon': Icons.auto_stories_outlined, 'label': 'Academics'},
      {'icon': Icons.shield_outlined, 'label': 'Student Care'},
      {'icon': Icons.diversity_3, 'label': 'Community'},
      {'icon': Icons.person_outline_rounded, 'label': 'Staff & HR'},
      {'icon': Icons.settings, 'label': 'Administration'},
    ];

    const activeColor = Color(0xFFDB8750);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tabs.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          final isSelected = _selectedTab == idx;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: isSelected
                  ? activeColor.withValues(alpha: 0.15)
                  : theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => setState(() => _selectedTab = idx),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? activeColor
                          : theme.dividerColor.withValues(alpha: 0.15),
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        size: 18,
                        color: isSelected
                            ? activeColor
                            : theme.textTheme.bodyMedium?.color
                                ?.withValues(alpha: 0.8),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item['label'] as String,
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          fontSize: 13,
                          color: isSelected
                              ? activeColor
                              : theme.textTheme.bodyMedium?.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // --- Section 4: Tab Content Routing ---
  Widget _buildSelectedTabContent(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    switch (_selectedTab) {
      case 0:
        return _buildConsolidatedTab0CommandCenter(
            context, data, colors, theme);
      case 1:
        return _buildConsolidatedTab1AcademicsHub(context, data, colors, theme);
      case 2:
        return _buildConsolidatedTab2StudentCare(context, data, colors, theme);
      case 3:
        return _buildConsolidatedTab3Community(context, data, colors, theme);
      case 4:
        return _buildConsolidatedTab4StaffHR(context, data, colors, theme);
      case 5:
        return _buildConsolidatedTab5Administration(
            context, data, colors, theme);
      default:
        return _buildConsolidatedTab0CommandCenter(
            context, data, colors, theme);
    }
  }

  // ==========================================
  // TAB 0: 🏫 SCHOOL HEALTH (Overview & KPIs)
  // ==========================================
  Widget _buildTab0SchoolHealth(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Prominent Important Alerts
        _buildImportantAlertsSection(context, data, colors),
        const SizedBox(height: 28),

        // Main Two-Column Layout (Schedule, Attendance, Student Distribution, Activity)
        LayoutBuilder(
          builder: (context, constraints) {
            final bool isDesktop = constraints.maxWidth > 950;
            return Flex(
              direction: isDesktop ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: isDesktop ? 7 : 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTodayScheduleSection(context, data, colors),
                      const SizedBox(height: 24),
                      _buildAttendanceOverviewSection(context, data, colors),
                      const SizedBox(height: 24),
                      _buildRecentActivitySection(context, data, colors),
                    ],
                  ),
                ),
                if (isDesktop)
                  const SizedBox(width: 24)
                else
                  const SizedBox(height: 24),
                Expanded(
                  flex: isDesktop ? 5 : 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStudentOverviewSection(context, data, colors),
                      const SizedBox(height: 24),
                      _buildFinancialOverviewSection(context, data, colors),
                      const SizedBox(height: 24),
                      _buildAnnouncementsSection(context, data, colors),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  // ==========================================
  // TAB 1: 📚 ACADEMIC INTELLIGENCE
  // ==========================================
  Widget _buildTab1Academic(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Academic Intelligence Alert Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              const Icon(Icons.analytics_outlined,
                  color: AppTheme.primaryColor, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Automated Academic Intelligence Alert',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(data.academicIntelligence.alertMessage,
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white),
                child: const Text('Review Grade 6 Math'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Academic Performance Grid
        LayoutBuilder(
          builder: (context, constraints) {
            final int crossAxisCount = constraints.maxWidth > 900
                ? 4
                : (constraints.maxWidth > 600 ? 2 : 1);
            return GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: 100, // Fixed height for a minimalist look
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _KpiCard(
                  title: 'Students Exceeding Expectations',
                  numericValue:
                      data.academicIntelligence.studentsExceeding.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Performing above grade tier',
                  icon: Icons.trending_up,
                  tint: Colors.green,
                  iconColor: Colors.green,
                ),
                _KpiCard(
                  title: 'Students Below Expected Level',
                  numericValue: data.academicIntelligence.studentsBelowExpected
                      .toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Requires targeted support',
                  icon: Icons.trending_down,
                  tint: Colors.red,
                  iconColor: Colors.red,
                ),
                _KpiCard(
                  title: 'Students Needing Intervention',
                  numericValue:
                      data.academicIntelligence.interventionNeeded.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Active tutoring caseload',
                  icon: Icons.priority_high,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
                _KpiCard(
                  title: 'Math Performance Change',
                  numericValue:
                      data.academicIntelligence.mathPerformanceChange.abs(),
                  formatValue: (v) =>
                      '${data.academicIntelligence.mathPerformanceChange.isNegative ? "-" : "+"}${v.toStringAsFixed(1)}%',
                  hint: 'Compared to previous term',
                  icon: Icons.calculate_outlined,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        // Multi-Curriculum & University Metrics
        LayoutBuilder(
          builder: (context, constraints) {
            final int crossAxisCount = constraints.maxWidth > 900
                ? 3
                : (constraints.maxWidth > 600 ? 2 : 1);
            return GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: 100, // Fixed height for a minimalist look
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _KpiCard(
                  title: 'IB / IGCSE / AP Students',
                  numericValue: data.multiCurriculum.ibStudents.toDouble(),
                  formatValue: (v) =>
                      '${data.multiCurriculum.ibStudents} / ${data.multiCurriculum.igcseStudents} / ${data.multiCurriculum.apStudents}',
                  hint: data.multiCurriculum.highlight,
                  icon: Icons.public,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
                _KpiCard(
                  title: 'University Offers',
                  numericValue: data.universityStats.totalOffers.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint:
                      '${data.universityStats.earlyAdmissions} Early Admissions',
                  icon: Icons.school_outlined,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
                _KpiCard(
                  title: 'Top Destinations',
                  numericValue: 0,
                  formatValue: (v) => data.universityStats.topDestinations,
                  hint: 'Global university spread',
                  icon: Icons.map_outlined,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        _buildTodayScheduleSection(context, data, colors),
      ],
    );
  }

  // ==========================================
  // TAB 2: 👥 PEOPLE (Teachers, Staff, Parents, Multilingual)
  // ==========================================
  Widget _buildTab2People(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 950;
        return Flex(
          direction: isDesktop ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Column: Staff Performance & Multilingual Community
            Expanded(
              flex: isDesktop ? 6 : 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.co_present_outlined,
                                  color: Colors.green, size: 22),
                              const SizedBox(width: 10),
                              Text('Teacher & Staff Performance',
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildProgressRow(
                              context,
                              'Lesson Plans Submitted',
                              data.staffSummary.lessonPlansSubmitted,
                              Colors.green),
                          const SizedBox(height: 12),
                          _buildProgressRow(
                              context,
                              'Reports Submitted',
                              data.staffSummary.reportsSubmitted,
                              AppTheme.primaryColor),
                          const SizedBox(height: 12),
                          _buildProgressRow(
                              context,
                              'Staff Attendance',
                              data.staffSummary.staffAttendance,
                              AppTheme.primaryColor),
                          const SizedBox(height: 12),
                          _buildProgressRow(
                              context,
                              'Class Coverage Rate',
                              data.staffSummary.classCoverageRate.toDouble(),
                              AppTheme.primaryColor),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.language_outlined,
                                  color: AppTheme.primaryColor, size: 22),
                              const SizedBox(width: 10),
                              Text('Multilingual & International Community',
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatTile(
                                  context,
                                  '${data.internationalStats.nationalities}',
                                  'Nationalities represented',
                                  AppTheme.primaryColor),
                              _buildStatTile(
                                  context,
                                  '${data.internationalStats.homeLanguages}',
                                  'Home languages',
                                  AppTheme.primaryColor),
                              _buildStatTile(
                                  context,
                                  '${data.internationalStats.ealStudents}',
                                  'EAL / ESL Students',
                                  AppTheme.primaryColor),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.badge_outlined,
                                  color: AppTheme.primaryColor, size: 22),
                              const SizedBox(width: 10),
                              Text('Visa & HR Tracking',
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatTile(
                                  context,
                                  '${data.visaHrTracking.expiringVisas30Days}',
                                  'Visas Expiring (30d)',
                                  Colors.redAccent),
                              _buildStatTile(
                                  context,
                                  '${data.visaHrTracking.pendingContractRenewals}',
                                  'Pending Contracts',
                                  AppTheme.primaryColor),
                              _buildStatTile(
                                  context,
                                  '✓',
                                  data.visaHrTracking.housingAllowancesStatus,
                                  AppTheme.primaryColor),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (isDesktop)
              const SizedBox(width: 24)
            else
              const SizedBox(height: 24),
            // Right Column: Parent Engagement
            Expanded(
              flex: isDesktop ? 6 : 0,
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.family_restroom_outlined,
                                  color: AppTheme.primaryColor, size: 22),
                              const SizedBox(width: 10),
                              Text('Parent Engagement Analytics',
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                                color: AppTheme.primaryColor
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12)),
                            child: Text(
                                'Score: ${data.healthInfo.parentSatisfaction}%',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: AppTheme.primaryColor)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                          'International schools require active parent portal participation and communication tracking.',
                          style: TextStyle(fontSize: 13, color: Colors.grey)),
                      const SizedBox(height: 20),
                      _buildProgressRow(context, 'Parent Portal Active Usage',
                          88.0, Colors.green),
                      const SizedBox(height: 12),
                      _buildProgressRow(context, 'Announcement View Rate', 92.5,
                          AppTheme.primaryColor),
                      const SizedBox(height: 12),
                      _buildProgressRow(context, 'Parent Meeting Attendance',
                          84.0, AppTheme.primaryColor),
                      const SizedBox(height: 12),
                      _buildProgressRow(
                          context,
                          'Satisfaction Survey Score',
                          data.healthInfo.parentSatisfaction,
                          AppTheme.primaryColor),
                      const SizedBox(height: 24),
                      Text('Multilingual Communications',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatTile(
                              context,
                              '${data.commsSummary.activeBroadcasts}',
                              'Active Broadcasts',
                              AppTheme.primaryColor),
                          _buildStatTile(
                              context,
                              '${data.commsSummary.languagesSupported}',
                              'Languages Supported',
                              AppTheme.primaryColor),
                          _buildStatTile(
                              context,
                              '${data.commsSummary.pendingTranslations}',
                              'Pending Translations',
                              AppTheme.primaryColor),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // TAB 3: 🛡️ SAFEGUARDING & STUDENT WELFARE (Strict RBAC)
  // ==========================================
  Widget _buildTab3Safeguarding(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Confidentiality Badge
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              const Icon(Icons.security, color: Colors.red, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                        'CONFIDENTIAL SAFEGUARDING SYSTEM · CIS/WASC COMPLIANT',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.red)),
                    const SizedBox(height: 4),
                    Text(data.safeguarding.accessPolicy,
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                    color: Colors.red, borderRadius: BorderRadius.circular(6)),
                child: const Text('Authorized Personnel Only',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Safeguarding Overview Cards
        LayoutBuilder(
          builder: (context, constraints) {
            final int crossAxisCount = constraints.maxWidth > 900 ? 3 : 1;
            return GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: 100, // Fixed height for a minimalist look
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _KpiCard(
                  title: 'Open Safeguarding Cases',
                  numericValue: data.safeguarding.openCases.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Requires immediate action',
                  icon: Icons.warning_amber_rounded,
                  tint: Colors.red,
                  iconColor: Colors.red,
                ),
                _KpiCard(
                  title: 'Cases Under Review',
                  numericValue: data.safeguarding.underReview.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Assigned to safeguarding lead',
                  icon: Icons.search,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
                _KpiCard(
                  title: 'Resolved This Month',
                  numericValue: data.safeguarding.resolvedThisMonth.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Closed and archived securely',
                  icon: Icons.check_circle_outline,
                  tint: Colors.green,
                  iconColor: Colors.green,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Safeguarding Protocols & Welfare Logging',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text(
                    'All welfare reports, bullying concerns, and emergency medical incidents are logged with strict end-to-end encryption. Access is audited every 24 hours.',
                    style: TextStyle(fontSize: 13, color: Colors.grey)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TAB 4: 🧩 INCLUSION & SEN (Special Educational Needs)
  // ==========================================
  Widget _buildTab4Inclusion(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final int crossAxisCount = constraints.maxWidth > 900 ? 3 : 1;
            return GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: 100, // Fixed height for a minimalist look
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _KpiCard(
                  title: 'Students with Support Plans',
                  numericValue: data.inclusion.supportPlans.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Active learning support',
                  icon: Icons.psychology_outlined,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
                _KpiCard(
                  title: 'Active IEPs (Individual Plans)',
                  numericValue: data.inclusion.activeIeps.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Collaborative parent plans',
                  icon: Icons.assignment_turned_in_outlined,
                  tint: Colors.green,
                  iconColor: Colors.green,
                ),
                _KpiCard(
                  title: 'Pending IEP Reviews',
                  numericValue: data.inclusion.pendingReviews.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Scheduled this week',
                  icon: Icons.pending_actions,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.accessibility_new,
                        color: AppTheme.primaryColor, size: 22),
                    const SizedBox(width: 10),
                    Text('Inclusion Summary & Therapy Schedules',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(data.inclusion.summaryText,
                    style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TAB 5: 💰 FINANCE & COMPLIANCE
  // ==========================================
  Widget _buildTab5Finance(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Compliance Expiry Alert
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              const Icon(Icons.folder_shared_outlined,
                  color: AppTheme.primaryColor, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Document & Compliance Expiry Notice',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(data.internationalStats.complianceAlert,
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white),
                child: const Text('Review 5 Documents'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildFinancialOverviewSection(context, data, colors),
      ],
    );
  }

  // ==========================================
  // TAB 6: ⚙️ OPERATIONS & TRANSPORTATION
  // ==========================================
  Widget _buildTab6Operations(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Live Transportation Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              const Icon(Icons.directions_bus_filled_outlined,
                  color: Colors.green, size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Live Transportation Status & Bus GPS',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(data.operationsSummary.liveBusStatus,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.green)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(20)),
                child: const Text('Live GPS Active',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Operations Stats
        LayoutBuilder(
          builder: (context, constraints) {
            final int crossAxisCount = constraints.maxWidth > 900 ? 3 : 1;
            return GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: 100, // Fixed height for a minimalist look
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _KpiCard(
                  title: 'Open Maintenance Requests',
                  numericValue:
                      data.operationsSummary.openMaintenanceRequests.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Facilities & HVAC tickets',
                  icon: Icons.handyman_outlined,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
                _KpiCard(
                  title: 'Available Classrooms Today',
                  numericValue:
                      data.operationsSummary.availableClassrooms.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Ready for overflow sessions',
                  icon: Icons.meeting_room_outlined,
                  tint: Colors.green,
                  iconColor: Colors.green,
                ),
                _KpiCard(
                  title: 'Equipment & IT Issues',
                  numericValue:
                      data.operationsSummary.equipmentIssues.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Projectors & smartboards',
                  icon: Icons.computer,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        // Extracurricular & ECA Metrics
        LayoutBuilder(
          builder: (context, constraints) {
            final int crossAxisCount = constraints.maxWidth > 900
                ? 3
                : (constraints.maxWidth > 600 ? 2 : 1);
            return GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: 100, // Fixed height for a minimalist look
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _KpiCard(
                  title: 'Active Clubs / ECAs',
                  numericValue: data.ecaSummary.activeClubs.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'After-school activities running',
                  icon: Icons.sports_basketball_outlined,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
                _KpiCard(
                  title: 'Student Participation',
                  numericValue:
                      data.ecaSummary.studentParticipationPct.toDouble(),
                  formatValue: (v) => '${v.toInt()}%',
                  hint: 'Students in at least 1 ECA',
                  icon: Icons.group_outlined,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
                _KpiCard(
                  title: 'Pending Trip Consents',
                  numericValue: data.ecaSummary.pendingTripConsents.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Awaiting parent approval',
                  icon: Icons.flight_takeoff,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  // --- Helper Widgets for Tabs ---
  Widget _buildProgressRow(
      BuildContext context, String label, double percentage, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            Text('${percentage.toStringAsFixed(1)}%',
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percentage / 100.0,
            backgroundColor: color.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  // --- Existing Sections Retained and Enhanced ---
  Widget _buildTopKpiCards(
      BuildContext context, DashboardData data, MayaColors colors) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isMobile = constraints.maxWidth <= 800;
        final int crossAxisCount =
            constraints.maxWidth > 1300 ? 4 : (isMobile ? 1 : 2);
        final kpiItems = [
          {
            'title': 'Total Students',
            'value': data.kpis.totalStudents.toDouble(),
            'format': (double v) => v.toInt().toString(),
            'hint': '${data.kpis.activeStudents} active enrolled',
            'icon': Icons.school_outlined,
            'color': AppTheme.primaryColor,
          },
          {
            'title': 'Attendance Today',
            'value': data.kpis.attendanceToday,
            'format': (double v) => '${v.toStringAsFixed(1)}%',
            'hint': '+${data.kpis.attendanceTrend}% vs last week',
            'icon': Icons.check_circle_outline,
            'color': Colors.green,
          },
          {
            'title': 'Pending Fees',
            'value': data.kpis.outstandingAmount,
            'format': (double v) => '\$${v.toInt()}',
            'hint': '${data.kpis.pendingPayments} accounts pending',
            'icon': Icons.payments_outlined,
            'color': AppTheme.primaryColor,
          },
          {
            'title': 'Open Tasks & Alerts',
            'value': data.kpis.openTasks.toDouble(),
            'format': (double v) => v.toInt().toString(),
            'hint': '3 critical action items',
            'icon': Icons.assignment_outlined,
            'color': AppTheme.primaryColor,
          },
          {
            'title': 'Teachers & Staff',
            'value': data.kpis.totalTeachers.toDouble(),
            'format': (double v) => v.toInt().toString(),
            'hint': 'On duty across 4 divisions',
            'icon': Icons.people_outline,
            'color': AppTheme.primaryColor,
          },
          {
            'title': 'Upcoming Events',
            'value': data.kpis.upcomingEventsCount.toDouble(),
            'format': (double v) => v.toInt().toString(),
            'hint': 'Next: Parent-Teacher Meeting',
            'icon': Icons.event_outlined,
            'color': AppTheme.primaryColor,
          },
          {
            'title': 'Attention Required',
            'value': data.kpis.supportStudents.toDouble(),
            'format': (double v) => v.toInt().toString(),
            'hint': 'IEP plans & follow-up',
            'icon': Icons.warning_amber_rounded,
            'color': Colors.red,
          },
          {
            'title': 'Active Classes',
            'value': data.kpis.activeClasses.toDouble(),
            'format': (double v) => v.toInt().toString(),
            'hint': 'In session right now',
            'icon': Icons.class_outlined,
            'color': AppTheme.primaryColor,
          },
        ];

        if (isMobile) {
          final itemsToShow =
              _kpiExpandedMobile ? kpiItems : kpiItems.take(2).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: () =>
                    setState(() => _kpiExpandedMobile = !_kpiExpandedMobile),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFFDB8750).withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.analytics_outlined,
                              color: Color(0xFFDB8750), size: 20),
                          const SizedBox(width: 10),
                          Text(
                            'Key Performance Metrics (${kpiItems.length} KPIs)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.color,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            _kpiExpandedMobile ? 'Collapse' : 'Expand All',
                            style: const TextStyle(
                              color: Color(0xFFDB8750),
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _kpiExpandedMobile
                                ? Icons.expand_less
                                : Icons.expand_more,
                            color: const Color(0xFFDB8750),
                            size: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _kpiExpandedMobile
                      ? 1
                      : 2, // 2 side-by-side when collapsed to minimize space!
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 96,
                ),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: itemsToShow.length,
                itemBuilder: (context, index) {
                  final item = itemsToShow[index];
                  return MayaFadeSlideIn(
                    delay: Duration(milliseconds: 30 * index),
                    child: _KpiCard(
                      title: item['title'] as String,
                      numericValue: item['value'] as double,
                      formatValue: item['format'] as String Function(double),
                      hint: item['hint'] as String,
                      icon: item['icon'] as IconData,
                      tint: item['color'] as Color,
                      iconColor: item['color'] as Color,
                    ),
                  );
                },
              ),
            ],
          );
        }

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: 96,
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: kpiItems.length,
          itemBuilder: (context, index) {
            final item = kpiItems[index];
            return MayaFadeSlideIn(
              delay: Duration(milliseconds: 40 * index),
              child: _KpiCard(
                title: item['title'] as String,
                numericValue: item['value'] as double,
                formatValue: item['format'] as String Function(double),
                hint: item['hint'] as String,
                icon: item['icon'] as IconData,
                tint: item['color'] as Color,
                iconColor: item['color'] as Color,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildImportantAlertsSection(
      BuildContext context, DashboardData data, MayaColors colors) {
    return MayaFadeSlideIn(
      delay: const Duration(milliseconds: 500),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.notification_important_outlined,
                          color: AppTheme.primaryColor, size: 22),
                      const SizedBox(width: 10),
                      Text('Important Alerts & Actions',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  if (MediaQuery.of(context).size.width <= 800)
                    InkWell(
                      onTap: () => setState(
                          () => _alertsExpandedMobile = !_alertsExpandedMobile),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        child: Row(
                          children: [
                            Text(
                              _alertsExpandedMobile ? 'Collapse' : 'Expand All',
                              style: const TextStyle(
                                  color: Color(0xFFDB8750),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                                _alertsExpandedMobile
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                color: const Color(0xFFDB8750),
                                size: 18),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final bool isDesktop = constraints.maxWidth > 800;
                  if (isDesktop) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            child: _buildAlertColumn(context, 'Critical',
                                data.alertsCategorized.critical, Colors.red)),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _buildAlertColumn(
                                context,
                                'Needs Attention',
                                data.alertsCategorized.needsAttention,
                                AppTheme.primaryColor)),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _buildAlertColumn(
                                context,
                                'Completed',
                                data.alertsCategorized.completed,
                                Colors.green)),
                      ],
                    );
                  } else {
                    return _alertsExpandedMobile
                        ? Column(
                            children: [
                              _buildAlertColumn(context, 'Critical',
                                  data.alertsCategorized.critical, Colors.red),
                              const SizedBox(height: 16),
                              _buildAlertColumn(
                                  context,
                                  'Needs Attention',
                                  data.alertsCategorized.needsAttention,
                                  AppTheme.primaryColor),
                              const SizedBox(height: 16),
                              _buildAlertColumn(
                                  context,
                                  'Completed',
                                  data.alertsCategorized.completed,
                                  Colors.green),
                            ],
                          )
                        : _buildAlertColumn(
                            context,
                            'Critical (${data.alertsCategorized.critical.length})',
                            data.alertsCategorized.critical,
                            Colors.red);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlertColumn(BuildContext context, String title,
      List<String> items, Color headerColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: headerColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                      color: headerColor, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(title,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: headerColor)),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            const Text('No items',
                style: TextStyle(fontSize: 12, color: Colors.grey))
          else
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Expanded(
                          child: Text(item,
                              style:
                                  const TextStyle(fontSize: 12, height: 1.3))),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  Widget _buildTodayScheduleSection(
      BuildContext context, DashboardData data, MayaColors colors) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.schedule,
                        color: AppTheme.primaryColor, size: 20),
                    const SizedBox(width: 10),
                    Text('Today\'s School Schedule',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                      padding: EdgeInsets.zero, minimumSize: Size.zero),
                  child: const Text('Full Schedule >',
                      style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...data.scheduleToday.map((item) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${item.subject} — ${item.grade}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13)),
                            const SizedBox(height: 2),
                            Text(item.teacher,
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600])),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('${item.time}\n${item.room}',
                            style: const TextStyle(fontSize: 12, height: 1.3)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: item.status == 'In Progress'
                              ? Colors.green.withValues(alpha: 0.15)
                              : Colors.grey.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          item.status,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: item.status == 'In Progress'
                                ? Colors.green
                                : Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceOverviewSection(
      BuildContext context, DashboardData data, MayaColors colors) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.co_present_outlined,
                    color: AppTheme.primaryColor, size: 20),
                const SizedBox(width: 10),
                Text('Attendance Overview & Analytics',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatTile(context, '${data.attendanceStats.present}',
                    'Present', Colors.green),
                _buildStatTile(context, '${data.attendanceStats.absent}',
                    'Absent', Colors.red),
                _buildStatTile(context, '${data.attendanceStats.late}', 'Late',
                    AppTheme.primaryColor),
              ],
            ),
            const SizedBox(height: 20),
            Text('Weekly Trend (${data.attendanceStats.percentage}% avg)',
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey)),
            const SizedBox(height: 12),
            SizedBox(
              height: 180,
              child: AttendanceAreaChart(data: data.attendanceTrend),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile(
      BuildContext context, String value, String label, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildStudentOverviewSection(
      BuildContext context, DashboardData data, MayaColors colors) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.people_outline,
                    color: AppTheme.primaryColor, size: 20),
                const SizedBox(width: 10),
                Text('Student Overview',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            ...data.studentDistribution.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(item.label,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w500)),
                          Text('${item.value.toInt()} students',
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: item.value / 100.0,
                          backgroundColor:
                              AppTheme.primaryColor.withValues(alpha: 0.15),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AppTheme.primaryColor),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialOverviewSection(
      BuildContext context, DashboardData data, MayaColors colors) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_outlined,
                        color: AppTheme.primaryColor, size: 20),
                    const SizedBox(width: 10),
                    Text('Financial Overview',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                      padding: EdgeInsets.zero, minimumSize: Size.zero),
                  child: const Text('Finance Dept >',
                      style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  _buildFinancialRow(
                      'Collected This Month',
                      '\$${data.financialOverview.collectedThisMonth.toInt()}',
                      Colors.green),
                  const Divider(height: 20),
                  _buildFinancialRow(
                      'Pending Payments',
                      '\$${data.financialOverview.pendingPayments.toInt()}',
                      AppTheme.primaryColor),
                  const Divider(height: 20),
                  _buildFinancialRow(
                      'Overdue Payments',
                      '\$${data.financialOverview.overduePayments.toInt()}',
                      Colors.red),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Send Follow-Up for Overdue Accounts',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        Text(value,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: valueColor)),
      ],
    );
  }

  Widget _buildRecentActivitySection(
      BuildContext context, DashboardData data, MayaColors colors) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.history,
                    color: AppTheme.primaryColor, size: 20),
                const SizedBox(width: 10),
                Text('Recent Activity',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            ...data.recentActivity.map((act) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor:
                            AppTheme.primaryColor.withValues(alpha: 0.15),
                        child: Icon(_getActivityIcon(act.kind),
                            size: 16, color: AppTheme.primaryColor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(act.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 13)),
                            const SizedBox(height: 2),
                            Text(act.meta,
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600])),
                          ],
                        ),
                      ),
                      Text(act.time,
                          style:
                              TextStyle(fontSize: 11, color: Colors.grey[500])),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  IconData _getActivityIcon(String kind) {
    switch (kind) {
      case 'registration':
        return Icons.person_add_alt_1;
      case 'report':
        return Icons.assessment_outlined;
      case 'message':
        return Icons.message_outlined;
      case 'payment':
        return Icons.payments_outlined;
      case 'announcement':
        return Icons.campaign_outlined;
      default:
        return Icons.notifications_none;
    }
  }

  Widget _buildAnnouncementsSection(
      BuildContext context, DashboardData data, MayaColors colors) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.campaign_outlined,
                    color: AppTheme.primaryColor, size: 20),
                const SizedBox(width: 10),
                Text('Announcements & Events',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            ...data.announcements.map((ann) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                    border: ann.pinned
                        ? Border.all(
                            color: AppTheme.primaryColor.withValues(alpha: 0.4))
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                              child: Text(ann.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13))),
                          if (ann.pinned)
                            const Icon(Icons.push_pin,
                                size: 14, color: AppTheme.primaryColor),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(ann.body,
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey[700])),
                    ],
                  ),
                )),
            const Divider(height: 24),
            Text('Upcoming School Events',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.grey[600])),
            const SizedBox(height: 10),
            ...data.upcomingEvents.map((ev) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(ev.title,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w500)),
                      Text(ev.when,
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey[600])),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAB 7: ✨ MAYAAI ANALYSIS CENTER
  // ==========================================
  Widget _buildTab7MayaAiAnalysis(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildMayaAiBanner(context, theme, colors, data),
        const SizedBox(height: 24),
        Text('Predictive Institutional Intelligence',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.bodyLarge?.color)),
        const SizedBox(height: 4),
        const Text(
            'Real-time machine learning forecasts across attendance, curriculum, and financial operations.',
            style: TextStyle(fontSize: 13, color: Colors.grey)),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth > 900;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: isDesktop
                      ? (constraints.maxWidth - 32) / 3
                      : constraints.maxWidth,
                  child: _buildAiPredictionCard(
                    theme: theme,
                    title: 'Attendance & Retention Risk Model',
                    prediction: '98.2% Retention Forecast',
                    details:
                        'AI detects 4 primary students with early absentee signals correlated with Friday transport delays. Actioning bus schedule adjustment reduces risk by 85%.',
                    icon: Icons.timeline,
                    color: Colors.green,
                  ),
                ),
                SizedBox(
                  width: isDesktop
                      ? (constraints.maxWidth - 32) / 3
                      : constraints.maxWidth,
                  child: _buildAiPredictionCard(
                    theme: theme,
                    title: 'Curriculum & Assessment Shift',
                    prediction: '+3.4% Academic Growth Expected',
                    details:
                        'Grade 6 Mathematics requires targeted intervention before Term 2 exams. Deploying after-school math clinics and AI diagnostic practice quizzes will recover baseline.',
                    icon: Icons.school_outlined,
                    color: AppTheme.primaryColor,
                  ),
                ),
                SizedBox(
                  width: isDesktop
                      ? (constraints.maxWidth - 32) / 3
                      : constraints.maxWidth,
                  child: _buildAiPredictionCard(
                    theme: theme,
                    title: 'Tuition Cash Flow Forecaster',
                    prediction: '\$12,450 Pending Recovery',
                    details:
                        'Automated polite follow-up reminders scheduled via Parent Portal have an estimated 92% recovery rate within 7 business days without administrative friction.',
                    icon: Icons.payments_outlined,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildAiPredictionCard(
      {required ThemeData theme,
      required String title,
      required String prediction,
      required String details,
      required IconData icon,
      required Color color}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      shape: BoxShape.circle),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: theme.textTheme.bodyLarge?.color)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(prediction,
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 8),
            Text(details,
                style: TextStyle(
                    fontSize: 12,
                    color: theme.textTheme.bodySmall?.color
                        ?.withValues(alpha: 0.8),
                    height: 1.4)),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAB 8: 📝 ADMISSIONS & ENROLLMENT
  // ==========================================
  Widget _buildTab8Admissions(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Admissions Pipeline Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.how_to_reg,
                  color: AppTheme.primaryColor, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Admissions Pipeline Alert',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(data.admissionsPipeline.statusAlert,
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(120, 36),
                ),
                child: const Text('View Waitlist'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Admissions Metrics Grid
        LayoutBuilder(
          builder: (context, constraints) {
            final int crossAxisCount = constraints.maxWidth > 900
                ? 3
                : (constraints.maxWidth > 600 ? 2 : 1);
            return GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: 100, // Fixed height for a minimalist look
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _KpiCard(
                  title: 'Total Applications',
                  numericValue:
                      data.admissionsPipeline.totalApplications.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Active applications',
                  icon: Icons.assignment_outlined,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
                _KpiCard(
                  title: 'Waitlist Count',
                  numericValue:
                      data.admissionsPipeline.waitlistCount.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Pending availability',
                  icon: Icons.hourglass_empty,
                  tint: AppTheme.primaryColor,
                  iconColor: AppTheme.primaryColor,
                ),
                _KpiCard(
                  title: 'Enrolled This Term',
                  numericValue:
                      data.admissionsPipeline.enrolledThisTerm.toDouble(),
                  formatValue: (v) => v.toInt().toString(),
                  hint: 'Successfully onboarded',
                  icon: Icons.check_circle_outline,
                  tint: Colors.green,
                  iconColor: Colors.green,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  // ==========================================
  // TAB 9: 🏢 BOARDING & RESIDENTIAL
  // ==========================================
  Widget _buildTab9Boarding(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(
        children: [
          Icon(Icons.apartment, color: AppTheme.primaryColor, size: 24),
          SizedBox(width: 12),
          Text('Boarding & Residential Life',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
      const SizedBox(height: 16),
      LayoutBuilder(builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900
            ? 4
            : (constraints.maxWidth > 600 ? 2 : 1);
        return GridView(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 100, // Fixed height for a minimalist look
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _KpiCard(
              title: 'Total Capacity',
              numericValue: data.boardingStats.totalCapacity.toDouble(),
              formatValue: (v) => v.toInt().toString(),
              hint: 'Beds available',
              icon: Icons.bed,
              tint: AppTheme.primaryColor,
              iconColor: AppTheme.primaryColor,
            ),
            _KpiCard(
              title: 'Current Occupancy',
              numericValue: data.boardingStats.currentOccupancy.toDouble(),
              formatValue: (v) => v.toInt().toString(),
              hint: 'Active boarders',
              icon: Icons.sensor_occupied,
              tint: AppTheme.primaryColor,
              iconColor: AppTheme.primaryColor,
            ),
            _KpiCard(
              title: 'Active Exeats',
              numericValue: data.boardingStats.activeExeats.toDouble(),
              formatValue: (v) => v.toInt().toString(),
              hint: 'Approved weekend leaves',
              icon: Icons.directions_walk,
              tint: Colors.green,
              iconColor: Colors.green,
            ),
            _KpiCard(
              title: 'Pastoral Flags',
              numericValue: data.boardingStats.pastoralFlags.toDouble(),
              formatValue: (v) => v.toInt().toString(),
              hint: 'Requires attention',
              icon: Icons.flag,
              tint: data.boardingStats.pastoralFlags > 0
                  ? Colors.red
                  : Colors.green,
              iconColor: data.boardingStats.pastoralFlags > 0
                  ? Colors.red
                  : Colors.green,
            ),
          ],
        );
      }),
    ]);
  }

  // ==========================================
  // TAB 10: 📊 GLOBAL ASSESSMENTS
  // ==========================================
  Widget _buildTab10GlobalAssessments(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(
        children: [
          Icon(Icons.public, color: AppTheme.primaryColor, size: 24),
          SizedBox(width: 12),
          Text('Global Standardized Assessments (MAP/CAT4)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
      const SizedBox(height: 16),
      LayoutBuilder(builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900
            ? 3
            : (constraints.maxWidth > 600 ? 2 : 1);
        return GridView(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 100, // Fixed height for a minimalist look
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _KpiCard(
              title: 'MAP Math Avg Percentile',
              numericValue: data.globalAssessments.mapMathPercentile,
              formatValue: (v) => '${v.toStringAsFixed(1)}th',
              hint: 'Global benchmark comparison',
              icon: Icons.calculate,
              tint: AppTheme.primaryColor,
              iconColor: AppTheme.primaryColor,
            ),
            _KpiCard(
              title: 'MAP Reading Avg Percentile',
              numericValue: data.globalAssessments.mapReadingPercentile,
              formatValue: (v) => '${v.toStringAsFixed(1)}th',
              hint: 'Global benchmark comparison',
              icon: Icons.menu_book,
              tint: AppTheme.primaryColor,
              iconColor: AppTheme.primaryColor,
            ),
            _KpiCard(
              title: 'CAT4 Mean SAS',
              numericValue: data.globalAssessments.cat4MeanSAS,
              formatValue: (v) => v.toStringAsFixed(1),
              hint: 'Standard Age Score (avg 100)',
              icon: Icons.psychology,
              tint: AppTheme.primaryColor,
              iconColor: AppTheme.primaryColor,
            ),
          ],
        );
      }),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.event, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Next Testing Window: ${data.globalAssessments.nextTestingWindow}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    ]);
  }

  // ==========================================
  // TAB 11: 🏛️ MINISTRY COMPLIANCE
  // ==========================================
  Widget _buildTab11MinistryCompliance(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(
        children: [
          Icon(Icons.gavel, color: AppTheme.primaryColor, size: 24),
          SizedBox(width: 12),
          Text('Ministry & Regulatory Compliance',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
      const SizedBox(height: 16),
      LayoutBuilder(builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900
            ? 3
            : (constraints.maxWidth > 600 ? 2 : 1);
        return GridView(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 100, // Fixed height for a minimalist look
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _KpiCard(
              title: 'Expat Student Ratio',
              numericValue: data.ministryCompliance.expatRatio,
              formatValue: (v) => '${v.toStringAsFixed(1)}%',
              hint: 'Foreign nationals',
              icon: Icons.flight_land,
              tint: AppTheme.primaryColor,
              iconColor: AppTheme.primaryColor,
            ),
            _KpiCard(
              title: 'Local Student Ratio',
              numericValue: data.ministryCompliance.localRatio,
              formatValue: (v) => '${v.toStringAsFixed(1)}%',
              hint: 'Host country nationals',
              icon: Icons.home,
              tint: AppTheme.primaryColor,
              iconColor: AppTheme.primaryColor,
            ),
            _KpiCard(
              title: 'Host Language Compliance',
              numericValue:
                  data.ministryCompliance.isHostLanguageCompliant ? 1 : 0,
              formatValue: (v) => v == 1 ? 'Compliant' : 'Warning',
              hint: 'Statutory curriculum requirements',
              icon: data.ministryCompliance.isHostLanguageCompliant
                  ? Icons.check_circle
                  : Icons.warning,
              tint: data.ministryCompliance.isHostLanguageCompliant
                  ? Colors.green
                  : Colors.red,
              iconColor: data.ministryCompliance.isHostLanguageCompliant
                  ? Colors.green
                  : Colors.red,
            ),
          ],
        );
      }),
    ]);
  }

  // ==========================================
  // TAB 12: 🌍 ADVANCEMENT & ALUMNI
  // ==========================================
  Widget _buildTab12Advancement(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(
        children: [
          Icon(Icons.campaign, color: AppTheme.primaryColor, size: 24),
          SizedBox(width: 12),
          Text('Advancement, Fundraising & Alumni',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
      const SizedBox(height: 16),
      LayoutBuilder(builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900
            ? 4
            : (constraints.maxWidth > 600 ? 2 : 1);
        return GridView(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 100, // Fixed height for a minimalist look
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _KpiCard(
              title: 'Annual Fund Target',
              numericValue: data.advancementMetrics.annualFundTarget,
              formatValue: (v) => '\$${(v / 1000000).toStringAsFixed(1)}M',
              hint: 'Fundraising goal',
              icon: Icons.track_changes,
              tint: AppTheme.primaryColor,
              iconColor: AppTheme.primaryColor,
            ),
            _KpiCard(
              title: 'Fund Raised',
              numericValue: data.advancementMetrics.annualFundRaised,
              formatValue: (v) => '\$${(v / 1000000).toStringAsFixed(1)}M',
              hint: 'Current progress',
              icon: Icons.monetization_on,
              tint: Colors.green,
              iconColor: Colors.green,
            ),
            _KpiCard(
              title: 'Endowment Total',
              numericValue: data.advancementMetrics.endowmentTotal,
              formatValue: (v) => '\$${(v / 1000000).toStringAsFixed(1)}M',
              hint: 'Invested capital',
              icon: Icons.account_balance,
              tint: AppTheme.primaryColor,
              iconColor: AppTheme.primaryColor,
            ),
            _KpiCard(
              title: 'Alumni Engagement',
              numericValue: data.advancementMetrics.alumniEngagementRate,
              formatValue: (v) => '${v.toStringAsFixed(1)}%',
              hint: 'Active alumni network',
              icon: Icons.diversity_3,
              tint: AppTheme.primaryColor,
              iconColor: AppTheme.primaryColor,
            ),
          ],
        );
      }),
    ]);
  }

  // ==========================================
  // TAB 13: 🎓 STAFF CPD & IB TRAINING
  // ==========================================
  Widget _buildTab13StaffCPD(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(
        children: [
          Icon(Icons.model_training, color: AppTheme.primaryColor, size: 24),
          SizedBox(width: 12),
          Text('Staff CPD & Certification',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
      const SizedBox(height: 16),
      LayoutBuilder(builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900
            ? 4
            : (constraints.maxWidth > 600 ? 2 : 1);
        return GridView(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 100, // Fixed height for a minimalist look
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _KpiCard(
              title: 'Annual CPD Budget',
              numericValue: data.staffCPD.annualBudget,
              formatValue: (v) => '\$${(v / 1000).toStringAsFixed(0)}k',
              hint: 'Professional development',
              icon: Icons.savings,
              tint: AppTheme.primaryColor,
              iconColor: AppTheme.primaryColor,
            ),
            _KpiCard(
              title: 'Budget Spent',
              numericValue: data.staffCPD.budgetSpent,
              formatValue: (v) => '\$${(v / 1000).toStringAsFixed(1)}k',
              hint: 'Utilized funds',
              icon: Icons.payments,
              tint: AppTheme.primaryColor,
              iconColor: AppTheme.primaryColor,
            ),
            _KpiCard(
              title: 'IB/AP Workshops',
              numericValue: data.staffCPD.ibWorkshopsAttended.toDouble(),
              formatValue: (v) => v.toInt().toString(),
              hint: 'Staff trained this year',
              icon: Icons.workspace_premium,
              tint: AppTheme.primaryColor,
              iconColor: AppTheme.primaryColor,
            ),
            _KpiCard(
              title: 'Certifications Pending',
              numericValue: data.staffCPD.certificationsPending.toDouble(),
              formatValue: (v) => v.toInt().toString(),
              hint: 'Requires renewal',
              icon: Icons.hourglass_empty,
              tint: Colors.red,
              iconColor: Colors.red,
            ),
          ],
        );
      }),
    ]);
  }

  // ==========================================
  // CONSOLIDATED TABS (6 Hubs)
  // ==========================================

  Widget _buildConsolidatedTab0CommandCenter(BuildContext context,
      DashboardData data, MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAdminPortalFeaturesSection(context, theme, colors),
        const SizedBox(height: 32),
        _buildTab0SchoolHealth(context, data, colors, theme),
        const SizedBox(height: 32),
        _buildTab7MayaAiAnalysis(context, data, colors, theme),
      ],
    );
  }

  Widget _buildAdminPortalFeaturesSection(
      BuildContext context, ThemeData theme, MayaColors colors) {
    final features = [
      {
        'title': 'Document Center',
        'desc': 'Manage all institution documents securely',
        'icon': Icons.folder_copy_outlined,
        'color': Colors.brown,
        'route': '/documents'
      },
      {
        'title': 'Transport Management',
        'desc': 'Live GPS and bus route assignment',
        'icon': Icons.directions_bus_outlined,
        'color': Colors.amber.shade700,
        'route': '/transport'
      },
      {
        'title': 'Reports Engine',
        'desc': 'Generate multi-dimensional analytics',
        'icon': Icons.analytics_outlined,
        'color': Colors.cyan,
        'route': '/reports'
      },
      {
        'title': 'Support Desk',
        'desc': 'IT and maintenance ticketing system',
        'icon': Icons.support_agent_outlined,
        'color': Colors.deepOrange,
        'route': '/support'
      },
      {
        'title': 'System Settings',
        'desc': 'Configure core platform variables',
        'icon': Icons.settings_outlined,
        'color': Colors.blueGrey,
        'route': '/settings'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.dashboard_customize_outlined,
                  color: AppTheme.primaryColor, size: 24),
            ),
            const SizedBox(width: 12),
            Text('Admin Portal Integration',
                style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold, letterSpacing: -0.5)),
          ],
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 250,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 108,
          ),
          itemCount: features.length,
          itemBuilder: (context, index) {
            final f = features[index];
            final color = f['color'] as Color;
            return Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              elevation: 0,
              color: theme.cardColor,
              child: InkWell(
                onTap: () => context.go(f['route'] as String),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: color.withValues(alpha: 0.18)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child:
                            Icon(f['icon'] as IconData, color: color, size: 20),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        f['title'] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        f['desc'] as String,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildConsolidatedTab1AcademicsHub(BuildContext context,
      DashboardData data, MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTab1Academic(context, data, colors, theme),
        const SizedBox(height: 32),
        _buildTab10GlobalAssessments(context, data, colors, theme),
      ],
    );
  }

  Widget _buildConsolidatedTab2StudentCare(BuildContext context,
      DashboardData data, MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTab3Safeguarding(context, data, colors, theme),
        const SizedBox(height: 32),
        _buildTab4Inclusion(context, data, colors, theme),
        const SizedBox(height: 32),
        _buildTab9Boarding(context, data, colors, theme),
      ],
    );
  }

  Widget _buildConsolidatedTab3Community(BuildContext context,
      DashboardData data, MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTab8Admissions(context, data, colors, theme),
        const SizedBox(height: 32),
        _buildTab12Advancement(context, data, colors, theme),
      ],
    );
  }

  Widget _buildConsolidatedTab4StaffHR(BuildContext context, DashboardData data,
      MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTab2People(context, data, colors, theme),
        const SizedBox(height: 32),
        _buildTab13StaffCPD(context, data, colors, theme),
      ],
    );
  }

  Widget _buildConsolidatedTab5Administration(BuildContext context,
      DashboardData data, MayaColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTab5Finance(context, data, colors, theme),
        const SizedBox(height: 32),
        _buildTab6Operations(context, data, colors, theme),
        const SizedBox(height: 32),
        _buildTab11MinistryCompliance(context, data, colors, theme),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final double numericValue;
  final String Function(double) formatValue;
  final String hint;
  final IconData icon;
  final Color tint;
  final Color iconColor;

  const _KpiCard(
      {required this.title,
      required this.numericValue,
      required this.formatValue,
      required this.hint,
      required this.icon,
      required this.tint,
      required this.iconColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final displayIconColor =
        isDark ? Color.lerp(iconColor, Colors.white, 0.4)! : iconColor;
    final displayTint = isDark
        ? displayIconColor.withValues(alpha: 0.15)
        : tint.withValues(alpha: 0.12);

    return MayaHoverCard(
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : const Color(0xFFE5E7EB),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: displayTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: displayIconColor, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey[400] : const Color(0xFF6B7280),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      MayaAnimatedNumber(
                        value: numericValue,
                        format: formatValue,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleLarge?.color ??
                              (isDark ? Colors.white : const Color(0xFF111827)),
                          letterSpacing: -0.5,
                        ),
                      ),
                      if (hint.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            hint,
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? Colors.grey[500]
                                  : const Color(0xFF9CA3AF),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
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

class _MayaAnimatedLogo extends StatefulWidget {
  final Widget child;
  const _MayaAnimatedLogo({required this.child});

  @override
  State<_MayaAnimatedLogo> createState() => _MayaAnimatedLogoState();
}

class _MayaAnimatedLogoState extends State<_MayaAnimatedLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Floating up and down and slightly pulsing scale
        return Transform.translate(
          offset: Offset(0, -6 * _controller.value),
          child: Transform.scale(
            scale: 1.0 + (0.04 * _controller.value),
            child: widget.child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
