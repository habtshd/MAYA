import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/portal/teacher/presentation/providers/teacher_provider.dart';
import 'package:maya_flutter/portal/teacher/data/models/teacher_model.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';

class TeachersDirectoryScreen extends ConsumerStatefulWidget {
  const TeachersDirectoryScreen({super.key});

  @override
  ConsumerState<TeachersDirectoryScreen> createState() =>
      _TeachersDirectoryScreenState();
}

class _TeachersDirectoryScreenState
    extends ConsumerState<TeachersDirectoryScreen> {
  bool _isCompactView = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teachersAsync = ref.watch(filteredTeachersProvider);
    final filterState = ref.watch(teacherFilterProvider);
    final filterNotifier = ref.read(teacherFilterProvider.notifier);
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 768;
    final isTablet = MediaQuery.of(context).size.width >= 768 &&
        MediaQuery.of(context).size.width < 1024;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, theme),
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
                      _buildActiveFilters(filterState, filterNotifier, theme),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
          teachersAsync.when(
            data: (allTeachers) {
              final teachers = allTeachers.take(7).toList();
              if (teachers.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(filterNotifier, theme),
                );
              }

              if (isMobile || _isCompactView) {
                return SliverPadding(
                  padding:
                      const EdgeInsets.only(left: 24, right: 24, bottom: 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _buildTeacherCard(teachers[index], theme, context),
                      childCount: teachers.length,
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
                sliver: SliverToBoxAdapter(
                  child: _buildDetailedTable(
                      teachers, filterState, filterNotifier, theme, isTablet),
                ),
              );
            },
            loading: () => SliverFillRemaining(
              hasScrollBody: false,
              child: _buildLoadingState(theme, isMobile),
            ),
            error: (err, stack) => SliverFillRemaining(
              hasScrollBody: false,
              child: _buildErrorState(ref, theme),
            ),
          ),
        ],
      ),
    );
  }

  SliverAppBar _buildSliverAppBar(BuildContext context, ThemeData theme) {
    return SliverAppBar(
      backgroundColor: theme.scaffoldBackgroundColor,
      elevation: 0,
      pinned: true,
      toolbarHeight: 0,
    );
  }

  Widget _buildHeaderAndActions(
      BuildContext context, ThemeData theme, bool isMobile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Teachers',
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
                'Manage and view the teaching team at ${ref.watch(tenantProvider).name}.',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.textTheme.bodySmall?.color)),
          ],
        ),
        if (!isMobile)
          Row(
            children: [
              TextButton.icon(
                icon: const Icon(Icons.file_upload_outlined, size: 18),
                label: const Text('Import'),
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: theme.textTheme.bodyMedium?.color,
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                icon: const Icon(Icons.file_download_outlined, size: 18),
                label: const Text('Export'),
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: theme.textTheme.bodyMedium?.color,
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Teacher'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => context.go('/teachers/add'),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildSummaryCards(WidgetRef ref, ThemeData theme, bool isMobile) {
    return ref.watch(teachersProvider).when(
          data: (teachers) {
            final departments =
                teachers.map((t) => t.department).toSet().length;
            final subjects =
                teachers.expand((t) => t.subjectsTaught).toSet().length;
            final classes =
                teachers.fold(0, (sum, t) => sum + t.assignedClassesCount);

            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _summaryCard('Total Teachers', '${teachers.length}', Icons.people, AppTheme.primaryColor, theme, isMobile),
                _summaryCard('Departments', '$departments', Icons.domain, Colors.purple, theme, isMobile),
                _summaryCard('Subjects', '$subjects', Icons.menu_book, Colors.blue, theme, isMobile),
                _summaryCard('Classes', '$classes', Icons.class_outlined, Colors.green, theme, isMobile),
              ],
            );
          },
          loading: () => const Center(
              child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator())),
          error: (_, __) => const SizedBox(),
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

  Widget _buildSearchAndFilters(TeacherFilterState filterState,
      TeacherFilterNotifier notifier, ThemeData theme, bool isMobile) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.dividerColor.withAlpha(25)),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name, ID, or subject...',
                prefixIcon: const Icon(Icons.search, size: 20),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                suffixIcon: filterState.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          notifier.updateSearch('');
                        },
                      )
                    : null,
              ),
              onChanged: (value) => notifier.updateSearch(value),
            ),
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.filter_list, size: 18),
          label: const Text('Filter'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            side: BorderSide(color: theme.dividerColor.withAlpha(25)),
            backgroundColor: theme.cardColor,
          ),
          onPressed: () => _showFilterDialog(context, filterState, notifier),
        ),
        if (!isMobile) ...[
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.dividerColor.withAlpha(25)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.table_rows_outlined, size: 20),
                  color: !_isCompactView ? AppTheme.primaryColor : Colors.grey,
                  onPressed: () => setState(() => _isCompactView = false),
                  tooltip: 'Detailed Table View',
                ),
                Container(width: 1, height: 24, color: theme.dividerColor),
                IconButton(
                  icon: const Icon(Icons.grid_view_outlined, size: 20),
                  color: _isCompactView ? AppTheme.primaryColor : Colors.grey,
                  onPressed: () => setState(() => _isCompactView = true),
                  tooltip: 'Directory View',
                ),
              ],
            ),
          ),
        ]
      ],
    );
  }

  Widget _buildActiveFilters(TeacherFilterState filterState,
      TeacherFilterNotifier notifier, ThemeData theme) {
    List<Widget> chips = [];

    if (filterState.department != null) {
      chips.add(_filterChip('Dept: ${filterState.department}',
          () => notifier.setDepartment(null), theme));
    }
    if (filterState.subject != null) {
      chips.add(_filterChip('Subject: ${filterState.subject}',
          () => notifier.setSubject(null), theme));
    }
    if (filterState.gradeLevel != null) {
      chips.add(_filterChip('Grade: ${filterState.gradeLevel}',
          () => notifier.setGradeLevel(null), theme));
    }

    if (chips.isEmpty) return const SizedBox();

    return Row(
      children: [
        ...chips,
        TextButton(
          onPressed: () => notifier.clearFilters(),
          child: const Text('Clear All'),
        ),
      ],
    );
  }

  Widget _filterChip(String label, VoidCallback onDeleted, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Chip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        deleteIcon: const Icon(Icons.close, size: 14),
        onDeleted: onDeleted,
        backgroundColor: AppTheme.primaryColor.withAlpha(15),
        deleteIconColor: AppTheme.primaryColor,
        labelStyle: const TextStyle(color: AppTheme.primaryColor),
        side: BorderSide.none,
      ),
    );
  }

  Widget _buildDetailedTable(
      List<Teacher> teachers,
      TeacherFilterState filterState,
      TeacherFilterNotifier notifier,
      ThemeData theme,
      bool isTablet) {
    return Center(
        child: Container(
      constraints: const BoxConstraints(maxWidth: 1400),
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
            constraints: const BoxConstraints(minWidth: 1200),
            child: DataTable(
              headingRowColor:
                  WidgetStateProperty.all(theme.scaffoldBackgroundColor),
              dataRowMinHeight: 70,
              dataRowMaxHeight: 70,
              horizontalMargin: 24,
              columnSpacing: 24,
              dividerThickness: 0.5,
              sortColumnIndex: _getSortColumnIndex(filterState.sortBy),
              sortAscending: filterState.sortAscending,
              columns: [
                DataColumn(
                    label: const Text('Teacher',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    onSort: (i, b) => notifier.toggleSort('name')),
                if (!isTablet)
                  DataColumn(
                      label: const Text('Staff ID',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      onSort: (i, b) => notifier.toggleSort('id')),
                const DataColumn(
                    label: Text('Subjects',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                if (!isTablet)
                  const DataColumn(
                      label: Text('Classes',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: const Text('Teaching Load',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    onSort: (i, b) => notifier.toggleSort('load')),
                const DataColumn(
                    label: Text('Contact',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('')), // Actions
              ],
              rows: teachers.map((teacher) {
                return DataRow(
                  cells: [
                    DataCell(
                      InkWell(
                        onTap: () => context.go('/teachers/${teacher.id}'),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor:
                                  AppTheme.primaryColor.withAlpha(25),
                              child: Text(teacher.initials,
                                  style: const TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(teacher.fullName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                Text(teacher.jobTitle,
                                    style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!isTablet)
                      DataCell(
                        Row(
                          children: [
                            Text(teacher.id,
                                style: TextStyle(
                                    color: theme.textTheme.bodySmall?.color)),
                            const SizedBox(width: 4),
                            Icon(Icons.copy,
                                size: 12,
                                color: theme.textTheme.bodySmall?.color),
                          ],
                        ),
                      ),
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(teacher.subjectsTaught.isNotEmpty
                              ? teacher.subjectsTaught.first
                              : 'None'),
                          if (teacher.subjectsTaught.length > 1)
                            Text('+${teacher.subjectsTaught.length - 1} more',
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: AppTheme.primaryColor)),
                        ],
                      ),
                    ),
                    if (!isTablet)
                      DataCell(Text('${teacher.assignedClassesCount} Classes')),
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${teacher.teachingLoadHours} hrs/week',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500)),
                          Text('${teacher.assignedClassesCount} classes',
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.email_outlined, size: 18),
                            onPressed: () {},
                            tooltip: teacher.email,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                          IconButton(
                            icon: const Icon(Icons.phone_outlined, size: 18),
                            onPressed: () {},
                            tooltip: teacher.phone,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            onPressed: () =>
                                context.go('/teachers/${teacher.id}'),
                            child: const Text('View'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.more_vert, size: 20),
                            onPressed: () {},
                            color: theme.textTheme.bodySmall?.color,
                          ),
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
    ));
  }

  int _getSortColumnIndex(String sortBy) {
    switch (sortBy) {
      case 'name':
        return 0;
      case 'id':
        return 1;
      case 'department':
        return 2;
      case 'load':
        return 5; // Will be off if tablet, but simple enough for demo
      default:
        return 0;
    }
  }

  Widget _buildTeacherCard(
      Teacher teacher, ThemeData theme, BuildContext context) {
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
                  radius: 24,
                  backgroundColor: AppTheme.primaryColor.withAlpha(25),
                  child: Text(teacher.initials,
                      style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 18)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(teacher.fullName,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(teacher.jobTitle, style: theme.textTheme.bodySmall),
                      Text(teacher.id, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Department', style: theme.textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(teacher.department,
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 16),
                      Text('Classes', style: theme.textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text('${teacher.assignedClassesCount} Classes',
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Subjects', style: theme.textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(teacher.subjectsTaught.join(' • '),
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 16),
                      Text('Teaching Load', style: theme.textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text('${teacher.teachingLoadHours} hrs/week',
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                        icon: const Icon(Icons.email_outlined),
                        onPressed: () {}),
                    IconButton(
                        icon: const Icon(Icons.phone_outlined),
                        onPressed: () {}),
                  ],
                ),
                TextButton(
                  onPressed: () => context.go('/teachers/${teacher.id}'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                  ),
                  child: const Text('View Profile'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(TeacherFilterNotifier notifier, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: theme.dividerColor),
          const SizedBox(height: 16),
          Text('No teachers found',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Try adjusting your search or filters.',
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () {
                  _searchController.clear();
                  notifier.clearFilters();
                },
                child: const Text('Clear Filters'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () => context.go('/teachers/add'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Add Teacher'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(ThemeData theme, bool isMobile) {
    return const Center(
      child: CircularProgressIndicator(color: AppTheme.primaryColor),
    );
  }

  Widget _buildErrorState(WidgetRef ref, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: Colors.red.withAlpha(150)),
          const SizedBox(height: 16),
          Text('Unable to load teachers',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Please try again.', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ref.invalidate(teachersProvider),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog(BuildContext context, TeacherFilterState filterState,
      TeacherFilterNotifier notifier) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filter Teachers'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: filterState.department,
                decoration: const InputDecoration(labelText: 'Department'),
                items: ['Mathematics', 'Science', 'English', 'History']
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (val) {
                  notifier.setDepartment(val);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }
}
