import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/academics/classes/data/models/class_model.dart';
import 'package:maya_flutter/portal/admin/academics/classes/presentation/providers/class_provider.dart';

class ClassesDirectoryScreen extends ConsumerStatefulWidget {
  const ClassesDirectoryScreen({super.key});

  @override
  ConsumerState<ClassesDirectoryScreen> createState() =>
      _ClassesDirectoryScreenState();
}

class _ClassesDirectoryScreenState
    extends ConsumerState<ClassesDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    final isTablet = MediaQuery.of(context).size.width >= 768 && !isDesktop;
    final isMobile = MediaQuery.of(context).size.width < 768;

    final allClassesAsync = ref.watch(classesProvider);
    final allClasses = allClassesAsync.value ?? [];
    final filteredClasses = ref.watch(filteredClassesProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderAndActions(theme, isMobile),
                const SizedBox(height: 32),
                _buildSummaryCards(allClasses, theme, isMobile),
                const SizedBox(height: 32),
                _buildSearchAndFilters(theme, isMobile),
                const SizedBox(height: 24),
                if (filteredClasses.isEmpty)
                  _buildEmptyState(theme)
                else if (isMobile)
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredClasses.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) =>
                        _buildClassCard(filteredClasses[index], theme),
                  )
                else
                  _buildDetailedTable(filteredClasses, theme, isTablet),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderAndActions(ThemeData theme, bool isMobile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Classes',
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
                'Manage academic classes, sections, students, and teacher assignments.',
                style:
                    theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
          ],
        ),
        if (!isMobile)
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.file_download_outlined, size: 18),
                label: const Text('Export'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.upload_file_outlined, size: 18),
                label: const Text('Import'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  context.push('/classes/add');
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Class'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildSummaryCards(
      List<ClassModel> classes, ThemeData theme, bool isMobile) {
    final totalClasses = classes.length;
    final academicYears = classes.map((c) => c.academicYear).toSet().length;
    final gradeLevels = classes.map((c) => c.gradeLevel).toSet().length;
    final totalStudents =
        classes.fold<int>(0, (sum, c) => sum + c.studentCount);

    final cards = [
      _buildSummaryMetric('Total Classes', totalClasses.toString(), Icons.class_outlined, AppTheme.primaryColor, theme),
      _buildSummaryMetric('Academic Years', academicYears.toString(), Icons.calendar_month_outlined, Colors.purple, theme),
      _buildSummaryMetric('Grade Levels', gradeLevels.toString(), Icons.layers_outlined, Colors.blue, theme),
      _buildSummaryMetric('Enrolled Students', totalStudents.toString(), Icons.groups_outlined, Colors.green, theme),
    ];

    if (isMobile) {
      return Column(
        children: [
          Row(children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 16),
            Expanded(child: cards[1])
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: cards[2]),
            const SizedBox(width: 16),
            Expanded(child: cards[3])
          ]),
        ],
      );
    }

    return Row(
      children: cards
          .map((c) => Expanded(
              child:
                  Padding(padding: const EdgeInsets.only(right: 16), child: c)))
          .toList(),
    );
  }

  Widget _buildSummaryMetric(String title, String value, IconData icon, Color color, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final displayIconColor = isDark ? Color.lerp(color, Colors.white, 0.4)! : color;
    final displayTint = isDark ? displayIconColor.withValues(alpha: 0.15) : color.withValues(alpha: 0.1);

    return Container(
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

  Widget _buildSearchAndFilters(ThemeData theme, bool isMobile) {
    final filterState = ref.watch(classFilterProvider);
    final notifier = ref.read(classFilterProvider.notifier);

    // Extract unique values for filters
    final allClassesAsync = ref.read(classesProvider);
    final allClasses = allClassesAsync.value ?? [];
    final years = allClasses.map((c) => c.academicYear).toSet().toList()
      ..sort();
    final grades = allClasses.map((c) => c.gradeLevel).toSet().toList()..sort();
    final sections = allClasses.map((c) => c.section).toSet().toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              flex: isMobile ? 1 : 2,
              child: TextField(
                controller: _searchController,
                onChanged: (val) => notifier.setSearchQuery(val),
                decoration: InputDecoration(
                  hintText: '🔍 Search classes, grades, teachers, or rooms',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: theme.cardColor,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
            if (!isMobile) ...[
              const SizedBox(width: 16),
              _buildDropdownFilter('Year', filterState.academicYear, years,
                  (v) => notifier.setAcademicYear(v), theme),
              const SizedBox(width: 12),
              _buildDropdownFilter('Grade', filterState.grade, grades,
                  (v) => notifier.setGrade(v), theme),
              const SizedBox(width: 12),
              _buildDropdownFilter('Section', filterState.section, sections,
                  (v) => notifier.setSection(v), theme),
            ]
          ],
        ),
        if (filterState.academicYear != null ||
            filterState.grade != null ||
            filterState.section != null) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              if (filterState.academicYear != null)
                _buildFilterChip('Year: ${filterState.academicYear}',
                    () => notifier.setAcademicYear(null), theme),
              if (filterState.grade != null)
                _buildFilterChip('Grade: ${filterState.grade}',
                    () => notifier.setGrade(null), theme),
              if (filterState.section != null)
                _buildFilterChip('Section: ${filterState.section}',
                    () => notifier.setSection(null), theme),
              TextButton(
                onPressed: () => notifier.clearFilters(),
                child: const Text('Clear All',
                    style: TextStyle(color: AppTheme.primaryColor)),
              )
            ],
          )
        ]
      ],
    );
  }

  Widget _buildDropdownFilter(String hint, String? value, List<String> items,
      Function(String?) onChanged, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(hint),
          items: items
              .map((i) => DropdownMenuItem(value: i, child: Text(i)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildFilterChip(
      String label, VoidCallback onDeleted, ThemeData theme) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      onDeleted: onDeleted,
      backgroundColor: AppTheme.primaryColor.withAlpha(20),
      deleteIconColor: AppTheme.primaryColor,
      labelStyle: const TextStyle(color: AppTheme.primaryColor),
      side: BorderSide.none,
    );
  }

  Widget _buildDetailedTable(
      List<ClassModel> classes, ThemeData theme, bool isTablet) {
    return Container(
      width: double.infinity,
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
              dataRowMaxHeight: 70,
              dataRowMinHeight: 70,
              columns: [
                const DataColumn(
                    label: Text('Class',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(
                    label: Text('Grade Level',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(
                    label: Text('Section',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                if (!isTablet)
                  const DataColumn(
                      label: Text('Class Teacher',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(
                    label: Text('Students',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(
                    label: Text('Capacity',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(
                    label: Text('Room',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                if (!isTablet)
                  const DataColumn(
                      label: Text('Subjects',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('')),
              ],
              rows: classes.map((c) {
                return DataRow(
                  cells: [
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(c.className,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('Code: ${c.classCode}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    DataCell(Text(c.gradeLevel)),
                    DataCell(Text(c.section)),
                    if (!isTablet)
                      DataCell(
                        c.teachers.isEmpty
                            ? const Text('None assigned',
                                style: TextStyle(color: Colors.grey))
                            : Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor:
                                        AppTheme.primaryColor.withAlpha(30),
                                    child: Text(c.teachers.first.name[0],
                                        style: const TextStyle(
                                            fontSize: 10,
                                            color: AppTheme.primaryColor)),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(c.teachers.first.name,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w500),
                                            overflow: TextOverflow.ellipsis),
                                        if (c.teachers.length > 1)
                                          Text('+${c.teachers.length - 1} more',
                                              style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey)),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                      ),
                    DataCell(Text('${c.studentCount} Students')),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${c.studentCount} / ${c.capacity}'),
                          if (c.studentCount >= c.capacity) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                  color: Colors.red.withAlpha(20),
                                  borderRadius: BorderRadius.circular(4)),
                              child: const Text('Full',
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                            )
                          ]
                        ],
                      ),
                    ),
                    DataCell(Text(c.room.isNotEmpty ? c.room : 'Not Assigned',
                        style: TextStyle(
                            color: c.room.isEmpty ? Colors.grey : null))),
                    if (!isTablet)
                      DataCell(
                        Text(
                          c.subjects.isEmpty
                              ? '-'
                              : (c.subjects.length > 2
                                  ? '${c.subjects.take(2).join(', ')} +${c.subjects.length - 2}'
                                  : c.subjects.join(', ')),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                              onPressed: () => context.go('/classes/${c.id}'),
                              child: const Text('View')),
                          IconButton(
                              icon: const Icon(Icons.more_vert, size: 20),
                              onPressed: () {}),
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

  Widget _buildClassCard(ClassModel c, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(c.className,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18)),
              IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
            ],
          ),
          Text('${c.section} • ${c.classCode}',
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          if (c.teachers.isNotEmpty) ...[
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(c.teachers.first.name,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(width: 8),
                const Text('Class Teacher',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              const Icon(Icons.group, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              Text('${c.studentCount} Students',
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.room, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              Text(c.room.isNotEmpty ? c.room : 'Not Assigned',
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          if (c.subjects.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Subjects',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(c.subjects.join(' • '), style: const TextStyle(fontSize: 13)),
          ],
          const SizedBox(height: 16),
          const Divider(),
          Center(
            child: TextButton.icon(
              onPressed: () => context.go('/classes/${c.id}'),
              icon: const Icon(Icons.visibility, size: 18),
              label: const Text('View Class'),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: Column(
        children: [
          Icon(Icons.class_outlined,
              size: 64, color: AppTheme.primaryColor.withAlpha(50)),
          const SizedBox(height: 24),
          Text('No classes found',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Try adjusting your filters or create a new class.',
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () =>
                ref.read(classFilterProvider.notifier).clearFilters(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }
}
