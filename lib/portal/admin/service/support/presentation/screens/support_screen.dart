import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/service/support/presentation/providers/support_provider.dart';
import 'package:maya_flutter/portal/admin/service/support/data/models/support_model.dart';

class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  final _noteController = TextEditingController();
  final _tabs = const [
    'Overview',
    'Active Cases',
    'Support History',
    'Referrals'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(supportProvider);
    final theme = Theme.of(context);
    final maya = theme.extension<MayaColors>()!;
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, theme, maya, state, isDesktop),
            _buildTabBar(theme),
            Expanded(
              child: state.isLoading
                  ? _buildLoadingSkeleton(theme)
                  : state.error != null
                      ? _buildError(theme, state.error!)
                      : TabBarView(
                          controller: _tabController,
                          children: [
                            _buildOverviewTab(
                                context, theme, maya, state, isDesktop),
                            _buildCasesTab(
                                context, theme, maya, state.cases, isDesktop),
                            _buildHistoryTab(context, theme, maya, state.cases),
                            _buildReferralsTab(
                                context, theme, maya, state.cases),
                          ],
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: !isDesktop
          ? FloatingActionButton.extended(
              onPressed: () => _showCreateCaseDialog(context),
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_task_rounded),
              label: const Text('New Case'),
            )
          : null,
    );
  }

  // ── HEADER & TRIAGE COMMAND DASHBOARD ────────────────────────────────────
  Widget _buildHeader(BuildContext context, ThemeData theme, MayaColors maya,
      SupportState state, bool isDesktop) {
    return Container(
      color: theme.cardColor,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF047857)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF10B981).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.health_and_safety_rounded,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Student Wellness & Support Center',
                            style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5)),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF10B981).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('CONFIDENTIAL IEP & TRIAGE',
                              style: TextStyle(
                                  color: Color(0xFF10B981),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.6)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                        'Manage student interventions, IEP review schedules, and wellbeing check-ins',
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.6))),
                  ],
                ),
              ),
              if (isDesktop) ...[
                _buildPriorityFilter(theme),
                const SizedBox(width: 12),
                _buildStatusFilter(theme),
                const SizedBox(width: 14),
                ElevatedButton.icon(
                  onPressed: () => _showCreateCaseDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    elevation: 3,
                    shadowColor: const Color(0xFF10B981).withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.add_task_rounded, size: 18),
                  label: const Text('Open New Case',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),

          // Interactive Command Tiles
          _buildTriageCommandTiles(theme, state, isDesktop),
          const SizedBox(height: 18),

          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText:
                  'Search support cases by student name, grade, or counselor…',
              prefixIcon: const Icon(Icons.search_rounded,
                  size: 20, color: Color(0xFF10B981)),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        ref.read(supportProvider.notifier).setSearchQuery('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: theme.scaffoldBackgroundColor,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: theme.dividerColor.withValues(alpha: 0.2))),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: theme.dividerColor.withValues(alpha: 0.2))),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              isDense: true,
            ),
            onChanged: (v) =>
                ref.read(supportProvider.notifier).setSearchQuery(v),
          ),
        ],
      ),
    );
  }

  Widget _buildTriageCommandTiles(
      ThemeData theme, SupportState state, bool isDesktop) {
    final activeCount = state.cases
        .where((c) => c.status != 'Resolved' && c.status != 'Closed')
        .length;
    final urgentCount = state.cases
        .where((c) => c.priority == 'Urgent' || c.priority == 'High')
        .length;
    final iepCount = state.cases.where((c) => c.hasInterventionPlan).length;
    final overdueCount = state.cases.where((c) => c.isOverdue).length;

    final tiles = [
      _TriageTile(
        title: 'Active Support Cases',
        count: '$activeCount Cases',
        subtitle: 'Currently in monitoring',
        icon: Icons.assignment_turned_in_outlined,
        color: const Color(0xFF10B981),
        onTap: () {
          ref.read(supportProvider.notifier).setStatusFilter('In Progress');
          _tabController.animateTo(1);
        },
      ),
      _TriageTile(
        title: 'Urgent Priority (P1/P2)',
        count: '$urgentCount Urgent',
        subtitle: 'Requires immediate review',
        icon: Icons.warning_amber_rounded,
        color: const Color(0xFFEF4444),
        onTap: () {
          ref.read(supportProvider.notifier).setPriorityFilter('Urgent');
          _tabController.animateTo(1);
        },
      ),
      _TriageTile(
        title: 'Active IEP Plans',
        count: '$iepCount Students',
        subtitle: 'Custom intervention active',
        icon: Icons.psychology_outlined,
        color: const Color(0xFF8B5CF6),
        onTap: () {
          _tabController.animateTo(1);
        },
      ),
      _TriageTile(
        title: 'Overdue Follow-ups',
        count: '$overdueCount Overdue',
        subtitle: 'Scheduled review missed',
        icon: Icons.alarm_on_rounded,
        color: const Color(0xFFF59E0B),
        onTap: () {
          _tabController.animateTo(1);
        },
      ),
    ];

    if (isDesktop) {
      return Row(
        children: tiles
            .map((t) => Expanded(
                child: Padding(
                    padding: const EdgeInsets.only(right: 12), child: t)))
            .toList(),
      );
    }
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.1,
      children: tiles,
    );
  }

  Widget _buildPriorityFilter(ThemeData theme) {
    final state = ref.watch(supportProvider);
    const priorities = ['All Priorities', 'Urgent', 'High', 'Medium', 'Low'];
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: state.priorityFilter,
        isDense: true,
        borderRadius: BorderRadius.circular(8),
        items: priorities
            .map((p) => DropdownMenuItem(
                value: p, child: Text(p, style: const TextStyle(fontSize: 13))))
            .toList(),
        onChanged: (v) =>
            ref.read(supportProvider.notifier).setPriorityFilter(v!),
      ),
    );
  }

  Widget _buildStatusFilter(ThemeData theme) {
    final state = ref.watch(supportProvider);
    const statuses = [
      'All Statuses',
      'New',
      'In Progress',
      'Monitoring',
      'Resolved',
      'Closed'
    ];
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: state.statusFilter,
        isDense: true,
        borderRadius: BorderRadius.circular(8),
        items: statuses
            .map((s) => DropdownMenuItem(
                value: s, child: Text(s, style: const TextStyle(fontSize: 13))))
            .toList(),
        onChanged: (v) =>
            ref.read(supportProvider.notifier).setStatusFilter(v!),
      ),
    );
  }

  // ── TAB BAR ─────────────────────────────────────────────────────────────
  Widget _buildTabBar(ThemeData theme) {
    return Container(
      color: theme.cardColor,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor:
            theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
        indicator: BoxDecoration(
          color: const Color(0xFF10B981),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10B981).withValues(alpha: 0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelPadding: const EdgeInsets.symmetric(horizontal: 18),
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        tabs: _tabs.map((t) => Tab(height: 36, text: t)).toList(),
      ),
    );
  }

  // ── TAB 0: OVERVIEW ───────────────────────────────────────────────────────
  Widget _buildOverviewTab(BuildContext context, ThemeData theme,
      MayaColors maya, SupportState state, bool isDesktop) {
    final activeCases = state.cases
        .where((c) => c.status != 'Resolved' && c.status != 'Closed')
        .length;
    final urgentCases = state.cases
        .where((c) => c.priority == 'Urgent' || c.priority == 'High')
        .length;
    final iepPlans = state.cases.where((c) => c.hasInterventionPlan).length;
    final overdue = state.cases.where((c) => c.isOverdue).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SupportStatsRow(
            stats: [
              _StatCard(
                  label: 'Active Cases',
                  value: activeCases,
                  color: const Color(0xFF3B82F6),
                  icon: Icons.folder_shared_outlined),
              _StatCard(
                  label: 'High / Urgent Priority',
                  value: urgentCases,
                  color: const Color(0xFFEF4444),
                  icon: Icons.priority_high),
              _StatCard(
                  label: 'Intervention Plans (IEP)',
                  value: iepPlans,
                  color: const Color(0xFF10B981),
                  icon: Icons.psychology_outlined),
              _StatCard(
                  label: 'Overdue Follow-ups',
                  value: overdue,
                  color: const Color(0xFFF59E0B),
                  icon: Icons.alarm_on),
            ],
            isDesktop: isDesktop,
          ),
          const SizedBox(height: 24),
          Text('Recent Cases Requiring Attention',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...state.cases.take(4).map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildCaseCard(context, theme, c, 0),
              )),
        ],
      ),
    );
  }

  // ── TAB 1: ACTIVE CASES ──────────────────────────────────────────────────
  Widget _buildCasesTab(BuildContext context, ThemeData theme, MayaColors maya,
      List<SupportCase> allCases, bool isDesktop) {
    final filtered = ref.read(supportProvider.notifier).filteredCases;
    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.08),
                  shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_outline,
                  size: 48, color: Color(0xFF10B981)),
            ),
            const SizedBox(height: 16),
            Text('No support cases found',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Try adjusting your search criteria or triage filters above.',
                style: TextStyle(
                    color: theme.textTheme.bodySmall?.color
                        ?.withValues(alpha: 0.6))),
          ],
        ),
      );
    }

    if (isDesktop) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                flex: 6,
                child: _buildDesktopCaseTable(context, theme, filtered)),
            const SizedBox(width: 24),
            Expanded(flex: 4, child: _buildDetailPanel(context, theme)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) =>
          _buildCaseCard(context, theme, filtered[i], i),
    );
  }

  // ── TAB 2: SUPPORT HISTORY ───────────────────────────────────────────────
  Widget _buildHistoryTab(BuildContext context, ThemeData theme,
      MayaColors maya, List<SupportCase> allCases) {
    final resolved = allCases
        .where((c) => c.status == 'Resolved' || c.status == 'Closed')
        .toList();
    if (resolved.isEmpty) {
      return Center(
        child: Text('No resolved or closed cases yet.',
            style: TextStyle(
                color:
                    theme.textTheme.bodySmall?.color?.withValues(alpha: 0.5))),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: resolved.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) =>
          _buildCaseCard(context, theme, resolved[i], i),
    );
  }

  // ── TAB 3: REFERRALS ─────────────────────────────────────────────────────
  Widget _buildReferralsTab(BuildContext context, ThemeData theme,
      MayaColors maya, List<SupportCase> allCases) {
    final referrals = allCases.where((c) => c.referralSource != null).toList();
    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: referrals.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final c = referrals[i];
        return _buildCaseCard(context, theme, c, i,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6)),
              child: Text('Referred by ${c.referralSource}',
                  style: const TextStyle(
                      color: Color(0xFF8B5CF6),
                      fontSize: 11,
                      fontWeight: FontWeight.bold)),
            ));
      },
    );
  }

  // ── DESKTOP CASE TABLE ───────────────────────────────────────────────────
  Widget _buildDesktopCaseTable(
      BuildContext context, ThemeData theme, List<SupportCase> cases) {
    final selectedId = ref.watch(supportProvider).selectedCaseId;
    final dateFormat = DateFormat('MMM d');
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 700),
            child: DataTable(
              headingRowColor:
                  WidgetStateProperty.all(theme.scaffoldBackgroundColor),
              showCheckboxColumn: false,
              dataRowMaxHeight: 66,
              dataRowMinHeight: 54,
              columns: const [
                DataColumn(
                    label: Text('Student & Priority',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Type',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Priority',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Status',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Assigned Counselor',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text('Follow-up',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('')),
              ],
              rows: cases.map((c) {
                final isSelected = c.id == selectedId;
                final isOverdue = c.isOverdue;
                return DataRow(
                  selected: isSelected,
                  onSelectChanged: (_) =>
                      ref.read(supportProvider.notifier).selectCase(c.id),
                  color: WidgetStateProperty.resolveWith((states) {
                    if (isSelected) {
                      return const Color(0xFF10B981).withValues(alpha: 0.1);
                    }
                    if (states.contains(WidgetState.hovered)) {
                      return const Color(0xFF10B981).withValues(alpha: 0.04);
                    }
                    return null;
                  }),
                  cells: [
                    DataCell(
                      Row(
                        children: [
                          _buildPriorityIndicator(c.priority),
                          const SizedBox(width: 10),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.studentName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13)),
                              Text(c.grade,
                                  style: TextStyle(
                                      color: theme.textTheme.bodySmall?.color
                                          ?.withValues(alpha: 0.6),
                                      fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    DataCell(_buildTypeChip(c.supportType)),
                    DataCell(_buildPriorityChip(c.priority)),
                    DataCell(_buildStatusChip(c.status)),
                    DataCell(Text(c.assignedTo,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w500))),
                    DataCell(
                      c.nextFollowUp != null
                          ? Text(
                              dateFormat.format(c.nextFollowUp!),
                              style: TextStyle(
                                fontSize: 12,
                                color:
                                    isOverdue ? const Color(0xFFEF4444) : null,
                                fontWeight: isOverdue
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            )
                          : Text('—',
                              style: TextStyle(
                                  color: theme.textTheme.bodySmall?.color
                                      ?.withValues(alpha: 0.4),
                                  fontSize: 12)),
                    ),
                    DataCell(
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios_rounded,
                            size: 14),
                        onPressed: () =>
                            ref.read(supportProvider.notifier).selectCase(c.id),
                        splashRadius: 18,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  // ── CASE CARD (Mobile / Overview) ────────────────────────────────────────
  Widget _buildCaseCard(
      BuildContext context, ThemeData theme, SupportCase c, int index,
      {Widget? trailing}) {
    final notifier = ref.read(supportProvider.notifier);
    final selectedId = ref.watch(supportProvider).selectedCaseId;
    final isSelected = selectedId == c.id;
    final isOverdue = c.isOverdue;
    final dateFormat = DateFormat('MMM d, yyyy');

    return MayaFadeSlideIn(
      delay: Duration(milliseconds: index * 40),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF10B981)
                : isOverdue
                    ? const Color(0xFFEF4444).withValues(alpha: 0.4)
                    : theme.dividerColor.withValues(alpha: 0.15),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      blurRadius: 8)
                ]
              : [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2))
                ],
        ),
        child: InkWell(
          onTap: () => notifier.selectCase(isSelected ? null : c.id),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildPriorityIndicator(c.priority),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.studentName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                          Text(c.grade,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: theme.textTheme.bodySmall?.color
                                      ?.withValues(alpha: 0.6))),
                        ],
                      ),
                    ),
                    _buildStatusChip(c.status),
                    if (trailing != null) ...[
                      const SizedBox(width: 6),
                      trailing
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildTypeChip(c.supportType),
                    const SizedBox(width: 6),
                    _buildPriorityChip(c.priority),
                    if (c.hasInterventionPlan) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF10B981).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('IEP ACTIVE',
                            style: TextStyle(
                                color: Color(0xFF10B981),
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(c.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12,
                        color: theme.textTheme.bodyMedium?.color
                            ?.withValues(alpha: 0.75))),
                const SizedBox(height: 12),
                Divider(color: theme.dividerColor.withValues(alpha: 0.1)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.person_outline,
                        size: 14,
                        color: theme.textTheme.bodySmall?.color
                            ?.withValues(alpha: 0.5)),
                    const SizedBox(width: 4),
                    Text(c.assignedTo,
                        style: TextStyle(
                            fontSize: 11,
                            color: theme.textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.6))),
                    const Spacer(),
                    if (c.nextFollowUp != null) ...[
                      Icon(
                        isOverdue
                            ? Icons.alarm_on
                            : Icons.calendar_today_outlined,
                        size: 14,
                        color: isOverdue
                            ? const Color(0xFFEF4444)
                            : theme.textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        dateFormat.format(c.nextFollowUp!),
                        style: TextStyle(
                          fontSize: 11,
                          color: isOverdue
                              ? const Color(0xFFEF4444)
                              : theme.textTheme.bodySmall?.color
                                  ?.withValues(alpha: 0.6),
                          fontWeight:
                              isOverdue ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ],
                ),
                if (!_isDesktop(context)) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.note_add_outlined, size: 14),
                        label: const Text('Add Note',
                            style: TextStyle(fontSize: 12)),
                        onPressed: () => _showAddNoteSheet(context, c),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.swap_horiz, size: 14),
                        label: const Text('Status',
                            style: TextStyle(fontSize: 12)),
                        onPressed: () => _showStatusSheet(context, c),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 900;

  // ── DETAIL PANEL (desktop) ────────────────────────────────────────────────
  Widget _buildDetailPanel(BuildContext context, ThemeData theme) {
    final selectedCase = ref.read(supportProvider.notifier).selectedCase;
    if (selectedCase == null) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.15)),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.touch_app_outlined,
                  size: 48,
                  color:
                      theme.textTheme.bodySmall?.color?.withValues(alpha: 0.3)),
              const SizedBox(height: 12),
              Text('Select a student case to view intervention details',
                  style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodySmall?.color
                          ?.withValues(alpha: 0.5)),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }
    return _CaseDetailPanel(
      supportCase: selectedCase,
      onAddNote: (content) => ref
          .read(supportProvider.notifier)
          .addNote(selectedCase.id, content, 'Admin'),
      onStatusChange: (status) => ref
          .read(supportProvider.notifier)
          .updateStatus(selectedCase.id, status),
      onSnack: (msg) => _showSnack(context, msg),
    );
  }

  // ── PRIORITY & STATUS CHIPS ───────────────────────────────────────────────
  Widget _buildPriorityIndicator(String priority) {
    final color = _priorityColor(priority);
    return Container(
      width: 4,
      height: 42,
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
    );
  }

  Widget _buildPriorityChip(String priority) {
    final color = _priorityColor(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(priority,
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 11)),
    );
  }

  Color _priorityColor(String priority) {
    return switch (priority) {
      'Urgent' => const Color(0xFFEF4444),
      'High' => const Color(0xFFEC4899),
      'Medium' => const Color(0xFFF59E0B),
      _ => const Color(0xFF10B981),
    };
  }

  Widget _buildStatusChip(String status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(status.toUpperCase(),
          style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 10,
              letterSpacing: 0.5)),
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      'New' => const Color(0xFF3B82F6),
      'In Progress' => const Color(0xFF10B981),
      'Monitoring' => const Color(0xFF8B5CF6),
      'Resolved' => const Color(0xFF059669),
      _ => Colors.grey,
    };
  }

  Widget _buildTypeChip(String type) {
    final color = switch (type) {
      'Academic' => const Color(0xFF3B82F6),
      'Behavioral' => const Color(0xFFEF4444),
      'Emotional' => const Color(0xFFEC4899),
      'Medical' => const Color(0xFF10B981),
      'Language' => const Color(0xFF8B5CF6),
      _ => const Color(0xFFF59E0B),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(type,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  // ── CREATE CASE DIALOG ────────────────────────────────────────────────────
  void _showCreateCaseDialog(BuildContext context) {
    final studentNameCtrl = TextEditingController();
    final gradeCtrl = TextEditingController();
    final descriptionCtrl = TextEditingController();
    String selectedType = 'Academic';
    String selectedPriority = 'Medium';
    String selectedAssignee = 'School Counsellor';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.add_task_rounded,
                  color: Color(0xFF10B981), size: 20),
            ),
            const SizedBox(width: 12),
            const Text('Open New Support Case',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 480,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                      controller: studentNameCtrl,
                      decoration: InputDecoration(
                          labelText: 'Student Name *',
                          hintText: 'e.g. Liam Smith',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12))),
                  const SizedBox(height: 14),
                  TextField(
                      controller: gradeCtrl,
                      decoration: InputDecoration(
                          labelText: 'Grade / Class',
                          hintText: 'e.g. Grade 6B',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12))),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: selectedType,
                    decoration: InputDecoration(
                        labelText: 'Support Category',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12)),
                    items: [
                      'Academic',
                      'Behavioral',
                      'Emotional',
                      'Medical',
                      'Language',
                      'Social'
                    ]
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) => setS(() => selectedType = v!),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: selectedPriority,
                    decoration: InputDecoration(
                        labelText: 'Triage Priority Level',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12)),
                    items: ['Low', 'Medium', 'High', 'Urgent']
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (v) => setS(() => selectedPriority = v!),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: selectedAssignee,
                    decoration: InputDecoration(
                        labelText: 'Assign Specialist / Counselor',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12)),
                    items: [
                      'School Counsellor',
                      'Ms. Chen',
                      'Dr. Vance',
                      'Mr. Rivera',
                      'Ms. Thorne',
                      'School Nurse',
                      'Speech Therapist'
                    ]
                        .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                        .toList(),
                    onChanged: (v) => setS(() => selectedAssignee = v!),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: descriptionCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                        labelText: 'Concern Description / Goals *',
                        hintText:
                            'Detail background observed and initial goals…',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12)),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              ),
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('Create Case',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () async {
                if (studentNameCtrl.text.isEmpty ||
                    descriptionCtrl.text.isEmpty) {
                  _showSnack(context, 'Please fill in required fields');
                  return;
                }
                Navigator.pop(ctx);
                await ref.read(supportProvider.notifier).createCase(
                      studentName: studentNameCtrl.text,
                      studentId: '',
                      grade: gradeCtrl.text,
                      supportType: selectedType,
                      priority: selectedPriority,
                      description: descriptionCtrl.text,
                      assignedTo: selectedAssignee,
                    );
                if (context.mounted) {
                  _showSnack(context, 'Support case opened successfully');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddNoteSheet(BuildContext context, SupportCase c) {
    _noteController.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Observation Note – ${c.studentName}',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLines: 4,
              autofocus: true,
              decoration: InputDecoration(
                hintText:
                    'Enter intervention observation, parent contact note, or progress update…',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  if (_noteController.text.isEmpty) return;
                  Navigator.pop(ctx);
                  ref
                      .read(supportProvider.notifier)
                      .addNote(c.id, _noteController.text, 'Admin');
                  _showSnack(context, 'Observation note saved');
                },
                child: const Text('Save Note',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStatusSheet(BuildContext context, SupportCase c) {
    const statuses = ['New', 'In Progress', 'Monitoring', 'Resolved', 'Closed'];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Update Case Status – ${c.studentName}',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            ...statuses.map((s) => ListTile(
                  title: Text(s,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  leading: _buildStatusChip(s),
                  selected: c.status == s,
                  onTap: () {
                    Navigator.pop(ctx);
                    ref.read(supportProvider.notifier).updateStatus(c.id, s);
                    _showSnack(context, 'Case status updated to $s');
                  },
                )),
          ],
        ),
      ),
    );
  }

  // ── LOADING & ERROR STATES ────────────────────────────────────────────────
  Widget _buildLoadingSkeleton(ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: 5,
      itemBuilder: (_, i) => _SupportSkeletonCard(theme: theme),
    );
  }

  Widget _buildError(ThemeData theme, String error) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Color(0xFFEF4444)),
          const SizedBox(height: 16),
          Text('Failed to load support cases',
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: const Color(0xFFEF4444))),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => ref.read(supportProvider.notifier).fetchCases(),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _TriageTile extends StatelessWidget {
  final String title;
  final String count;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _TriageTile({
    required this.title,
    required this.count,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(count,
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: color)),
                  Text(title,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600)),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 10,
                          color: theme.textTheme.bodySmall?.color
                              ?.withValues(alpha: 0.6))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── STATS ROW WIDGET ─────────────────────────────────────────────────────────
class _SupportStatsRow extends StatelessWidget {
  final List<_StatCard> stats;
  final bool isDesktop;
  const _SupportStatsRow({required this.stats, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    if (isDesktop) {
      return Row(
        children: stats
            .map((s) => Expanded(
                child: Padding(
                    padding: const EdgeInsets.only(right: 12), child: s)))
            .toList(),
      );
    }
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.0,
      children: stats,
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$value',
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold, color: color)),
              Text(label,
                  style: TextStyle(
                      fontSize: 11,
                      color: theme.textTheme.bodySmall?.color
                          ?.withValues(alpha: 0.6))),
            ],
          ),
        ],
      ),
    );
  }
}

// ── CASE DETAIL PANEL ─────────────────────────────────────────────────────────
class _CaseDetailPanel extends StatefulWidget {
  final SupportCase supportCase;
  final void Function(String) onAddNote;
  final void Function(String) onStatusChange;
  final void Function(String) onSnack;
  const _CaseDetailPanel(
      {required this.supportCase,
      required this.onAddNote,
      required this.onStatusChange,
      required this.onSnack});

  @override
  State<_CaseDetailPanel> createState() => _CaseDetailPanelState();
}

class _CaseDetailPanelState extends State<_CaseDetailPanel> {
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = widget.supportCase;
    final dateFormat = DateFormat('MMM d, yyyy · HH:mm');
    final followUpFormat = DateFormat('MMMM d, yyyy');
    const statuses = ['New', 'In Progress', 'Monitoring', 'Resolved', 'Closed'];

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.15)),
      ),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header
          Row(
            children: [
              CircleAvatar(
                backgroundColor:
                    const Color(0xFF10B981).withValues(alpha: 0.15),
                radius: 24,
                child: Text(c.studentName.isNotEmpty ? c.studentName[0] : '?',
                    style: const TextStyle(
                        color: Color(0xFF10B981),
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.studentName,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('${c.grade} · Case ID: ${c.id}',
                        style: TextStyle(
                            fontSize: 12,
                            color: theme.textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.6))),
                  ],
                ),
              ),
              if (c.hasInterventionPlan)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                  ),
                  child: const Text('IEP ACTIVE',
                      style: TextStyle(
                          color: Color(0xFF10B981),
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),

          // Key info
          _detailRow(
              theme, Icons.category_outlined, 'Support Type', c.supportType),
          _detailRow(
              theme, Icons.person_outline, 'Assigned Counselor', c.assignedTo),
          _detailRow(theme, Icons.source_outlined, 'Referral Source',
              c.referralSource ?? 'Internal Assessment'),
          if (c.nextFollowUp != null)
            _detailRow(theme, Icons.calendar_today_outlined,
                'Next Scheduled Review', followUpFormat.format(c.nextFollowUp!),
                highlight: c.isOverdue),
          const SizedBox(height: 12),

          // Description
          Text('Case Goals & Concern Description',
              style: theme.textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(c.description,
                style: theme.textTheme.bodySmall?.copyWith(height: 1.5)),
          ),
          const SizedBox(height: 16),

          // Status update
          Text('Update Case Status',
              style: theme.textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: statuses.map((s) {
              final isActive = c.status == s;
              final color = _statusColor(s);
              return GestureDetector(
                onTap: () => widget.onStatusChange(s),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isActive ? color : color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: color.withValues(alpha: isActive ? 0 : 0.3)),
                  ),
                  child: Text(s,
                      style: TextStyle(
                          color: isActive ? Colors.white : color,
                          fontWeight: FontWeight.w600,
                          fontSize: 12)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // History
          Text('Intervention Timeline & Notes (${c.history.length})',
              style: theme.textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (c.history.isEmpty)
            Text('No timeline notes recorded yet.',
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.textTheme.bodySmall?.color
                        ?.withValues(alpha: 0.5)))
          else
            ...c.history.map((n) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(10),
                    border: const Border(
                        left: BorderSide(color: Color(0xFF10B981), width: 3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(n.author,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 12)),
                          const Spacer(),
                          Text(dateFormat.format(n.createdAt),
                              style: TextStyle(
                                  fontSize: 10,
                                  color: theme.textTheme.bodySmall?.color
                                      ?.withValues(alpha: 0.5))),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(n.content,
                          style: const TextStyle(fontSize: 12, height: 1.4)),
                    ],
                  ),
                )),

          const SizedBox(height: 14),
          // Add note
          TextField(
            controller: _noteCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText:
                  'Add new session progress, parent communication, or follow-up note…',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              contentPadding: const EdgeInsets.all(12),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.send_rounded, size: 16),
              label: const Text('Save Observation Note',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () {
                if (_noteCtrl.text.isEmpty) return;
                widget.onAddNote(_noteCtrl.text);
                _noteCtrl.clear();
                widget.onSnack('Observation note saved');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(ThemeData theme, IconData icon, String label, String value,
      {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon,
              size: 14,
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.5)),
          const SizedBox(width: 8),
          Text('$label: ',
              style: TextStyle(
                  fontSize: 12,
                  color: theme.textTheme.bodySmall?.color
                      ?.withValues(alpha: 0.6))),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: highlight ? const Color(0xFFEF4444) : null)),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      'New' => const Color(0xFF3B82F6),
      'In Progress' => const Color(0xFF10B981),
      'Monitoring' => const Color(0xFF8B5CF6),
      'Resolved' => const Color(0xFF059669),
      _ => Colors.grey,
    };
  }
}

// ── SKELETON ──────────────────────────────────────────────────────────────────
class _SupportSkeletonCard extends StatefulWidget {
  final ThemeData theme;
  const _SupportSkeletonCard({required this.theme});

  @override
  State<_SupportSkeletonCard> createState() => _SupportSkeletonCardState();
}

class _SupportSkeletonCardState extends State<_SupportSkeletonCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 110,
        decoration: BoxDecoration(
          color: Color.lerp(widget.theme.cardColor,
              widget.theme.dividerColor.withValues(alpha: 0.15), _anim.value),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

// Re-export for cross-use
class MayaFadeSlideIn extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const MayaFadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 400),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: Curves.easeOutQuart,
      builder: (context, value, childWidget) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: childWidget,
          ),
        );
      },
      child: child,
    );
  }
}
