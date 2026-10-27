import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/staff/presentation/providers/staff_provider.dart';
import 'package:maya_flutter/portal/admin/people/staff/data/models/staff_model.dart';

class StaffDirectoryScreen extends ConsumerStatefulWidget {
  const StaffDirectoryScreen({super.key});

  @override
  ConsumerState<StaffDirectoryScreen> createState() =>
      _StaffDirectoryScreenState();
}

class _StaffDirectoryScreenState extends ConsumerState<StaffDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 768;
    final isTablet = MediaQuery.of(context).size.width >= 768 &&
        MediaQuery.of(context).size.width < 1024;

    final staffList = ref.watch(filteredStaffProvider);
    final filterState = ref.watch(staffFilterProvider);
    final filterNotifier = ref.read(staffFilterProvider.notifier);
    final isLoading = ref.watch(staffProvider).isLoading;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderAndActions(context, theme, isMobile),
                      const SizedBox(height: 24),
                      _buildSummaryCards(ref, theme, isMobile),
                      const SizedBox(height: 32),
                      _buildSearchAndFilters(
                          filterState, filterNotifier, theme, isMobile),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: isLoading
                      ? const Center(
                          child: Padding(
                              padding: EdgeInsets.all(32),
                              child: CircularProgressIndicator()))
                      : staffList.isEmpty
                          ? _buildEmptyState(theme, filterNotifier)
                          : isMobile
                              ? _buildMobileCardView(staffList.take(7).toList(), theme)
                              : _buildDetailedTable(staffList.take(7).toList(), filterState,
                                  filterNotifier, theme, isTablet),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildHeaderAndActions(
      BuildContext context, ThemeData theme, bool isMobile) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Staff',
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Manage non-teaching staff across all departments.',
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.go('/staff/add'),
              icon: const Icon(Icons.add),
              label: const Text('Add Staff'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Staff',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Manage non-teaching staff across all departments.',
                  style:
                      theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
            ],
          ),
        ),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download, size: 18),
              label: const Text('Import'),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.upload, size: 18),
              label: const Text('Export'),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () => context.go('/staff/add'),
              icon: const Icon(Icons.add),
              label: const Text('Add Staff'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCards(WidgetRef ref, ThemeData theme, bool isMobile) {
    final staff = ref.watch(staffProvider).staffList;
    if (staff.isEmpty) return const SizedBox();

    final totalStaff = staff.length;
    final fullTime =
        staff.where((s) => s.employmentStatus == 'Full-time').length;
    final departments = staff.map((s) => s.department).toSet().length;
    final active = staff.where((s) => s.status == 'active').length;

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _summaryCard('Total Staff', '$totalStaff', Icons.badge_outlined, AppTheme.primaryColor, theme, isMobile),
        _summaryCard('Active Employees', '$active', Icons.check_circle_outline, Colors.green, theme, isMobile),
        _summaryCard('Full-time', '$fullTime', Icons.work_outline, Colors.blue, theme, isMobile),
        _summaryCard('Departments', '$departments', Icons.apartment, Colors.purple, theme, isMobile),
      ],
    );
  }

  Widget _summaryCard(
      String title, String value, IconData icon, Color color, ThemeData theme, bool isMobile) {
    final width = isMobile ? 180.0 : 220.0;
    final isDark = theme.brightness == Brightness.dark;
    final displayIconColor = isDark ? Color.lerp(color, Colors.white, 0.4)! : color;
    final displayTint = isDark ? displayIconColor.withValues(alpha: 0.15) : color.withValues(alpha: 0.1);

    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE5E7EB),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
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
          const SizedBox(width: 16),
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
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.titleLarge?.color ?? (isDark ? Colors.white : const Color(0xFF111827)),
                    letterSpacing: -0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(StaffFilterState filterState,
      StaffFilterNotifier notifier, ThemeData theme, bool isMobile) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.dividerColor.withAlpha(25)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: notifier.updateSearch,
              decoration: const InputDecoration(
                hintText: 'Search staff by name or role...',
                prefixIcon: Icon(Icons.search, color: Colors.grey),
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
        ),
        if (!isMobile) const SizedBox(width: 16),
        if (!isMobile)
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.dividerColor.withAlpha(25)),
            ),
            child: DropdownButtonHideUnderline(
              child: ButtonTheme(
                alignedDropdown: true,
                child: DropdownButton<String>(
                  value: filterState.departmentFilter,
                  hint: const Text('Department'),
                  icon: const Icon(Icons.keyboard_arrow_down),
                  items: [
                    'Administration',
                    'IT',
                    'Finance',
                    'Front Office',
                    'Facilities',
                    'Transport'
                  ].map((String value) {
                    return DropdownMenuItem<String>(
                        value: value, child: Text(value));
                  }).toList(),
                  onChanged: notifier.updateDepartment,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDetailedTable(
      List<StaffModel> staffList,
      StaffFilterState filterState,
      StaffFilterNotifier notifier,
      ThemeData theme,
      bool isTablet) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 1000),
            child: DataTable(
              headingRowColor:
                  WidgetStateProperty.all(theme.scaffoldBackgroundColor),
              dataRowMinHeight: 70,
              dataRowMaxHeight: 70,
              horizontalMargin: 24,
              columnSpacing: 24,
              dividerThickness: 0.5,
              sortColumnIndex: filterState.sortBy == 'name'
                  ? 0
                  : (filterState.sortBy == 'department' ? 2 : 4),
              sortAscending: filterState.sortAscending,
              columns: [
                DataColumn(
                    label: const Text('Staff Member',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    onSort: (i, b) => notifier.toggleSort('name')),
                const DataColumn(
                    label: Text('Role',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: const Text('Department',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    onSort: (i, b) => notifier.toggleSort('department')),
                if (!isTablet)
                  const DataColumn(
                      label: Text('Contact',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('')),
              ],
              rows: staffList.map((staff) {
                return DataRow(
                  cells: [
                    DataCell(
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor:
                                AppTheme.primaryColor.withAlpha(25),
                            child: Text(staff.initials,
                                style: const TextStyle(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13)),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(staff.fullName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              Text(staff.id, style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ],
                      ),
                    ),
                    DataCell(Text(staff.jobTitle)),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(staff.department,
                            style: const TextStyle(
                                color: AppTheme.primaryColor, fontSize: 12)),
                      ),
                    ),
                    if (!isTablet)
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(staff.email,
                                style: const TextStyle(
                                    fontSize: 13, color: Colors.blue)),
                            Text(staff.phone,
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                              onPressed: () => context.go('/staff/${staff.id}'),
                              child: const Text('View')),
                          IconButton(
                              icon: const Icon(Icons.more_vert, size: 20),
                              onPressed: () {},
                              color: theme.textTheme.bodySmall?.color),
                        ],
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

  Widget _buildMobileCardView(List<StaffModel> staffList, ThemeData theme) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: staffList.length,
      itemBuilder: (context, index) {
        final staff = staffList[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.dividerColor.withAlpha(25)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppTheme.primaryColor.withAlpha(25),
                      child: Text(staff.initials,
                          style: const TextStyle(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(staff.fullName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(staff.jobTitle,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withAlpha(20),
                      borderRadius: BorderRadius.circular(4)),
                  child: Text(staff.department,
                      style: const TextStyle(
                          color: AppTheme.primaryColor, fontSize: 12)),
                ),
                const Divider(height: 24),
                Text('✉ ${staff.email}',
                    style: const TextStyle(color: Colors.blue)),
                const SizedBox(height: 4),
                Text('📞 ${staff.phone}'),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.go('/staff/${staff.id}'),
                    child: const Text('View Profile'),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(ThemeData theme, StaffFilterNotifier notifier) {
    return Container(
      padding: const EdgeInsets.all(48),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.badge_outlined, size: 64, color: theme.dividerColor),
          const SizedBox(height: 16),
          Text('No staff found',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Try adjusting your search or filters.',
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: notifier.clearAllFilters,
            child: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }
}
