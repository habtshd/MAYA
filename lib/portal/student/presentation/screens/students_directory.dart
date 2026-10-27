import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/portal/student/presentation/providers/student_provider.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/student/data/models/student_model.dart';

class StudentsDirectoryScreen extends ConsumerStatefulWidget {
  const StudentsDirectoryScreen({super.key});

  @override
  ConsumerState<StudentsDirectoryScreen> createState() =>
      _StudentsDirectoryScreenState();
}

class _StudentsDirectoryScreenState
    extends ConsumerState<StudentsDirectoryScreen> {
  String _searchQuery = '';
  String _selectedGrade = 'All Grades';
  String _selectedStatus = 'All GPAs';
  String _selectedSupport = 'All Support';

  final Set<String> _selectedStudentIds = {};

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(studentsProvider);
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    if (state.isLoading && state.students.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (state.error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(state.error!,
                  style:
                      theme.textTheme.titleLarge?.copyWith(color: Colors.red)),
              const SizedBox(height: 16),
              ElevatedButton(
                child: const Text('Retry'),
                onPressed: () =>
                    ref.read(studentsProvider.notifier).fetchStudents(),
              ),
            ],
          ),
        ),
      );
    }

    // Advanced Filtering
    final filteredStudents = state.students.where((s) {
      final matchesSearch =
          s.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              s.id.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesGrade =
          _selectedGrade == 'All Grades' || s.grade == _selectedGrade;

      bool matchesGpa = true;
      if (_selectedStatus == 'GPA >= 3.0') matchesGpa = s.gpa >= 3.0;
      if (_selectedStatus == 'GPA < 3.0') matchesGpa = s.gpa < 3.0;

      final matchesSupport = _selectedSupport == 'All Support' ||
          (_selectedSupport == 'Active Support' && s.supportPlan) ||
          (_selectedSupport == 'No Support' && !s.supportPlan);

      return matchesSearch && matchesGrade && matchesGpa && matchesSupport;
    }).toList();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, theme),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1300),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryCards(context, state.students, isDesktop),
                      const SizedBox(height: 32),
                      _buildFilterBar(theme, isDesktop),
                      const SizedBox(height: 16),
                      _buildStudentsList(filteredStudents.take(7).toList(), isDesktop, theme),
                      const SizedBox(height: 120), // Bottom padding
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, ThemeData theme) {
    return SliverAppBar(
      pinned: true,
      elevation: 0,
      backgroundColor: theme.scaffoldBackgroundColor,
      title:
          const Text('Students', style: TextStyle(fontWeight: FontWeight.bold)),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.upload_file),
            label: const Text('Import'),
            onPressed: () {},
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.download),
            label: const Text('Export'),
            onPressed: () {},
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(
              right: 16.0, left: 4.0, top: 8.0, bottom: 8.0),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add Student'),
            onPressed: () => context.push('/students/add'),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards(
      BuildContext context, List<Student> students, bool isDesktop) {
    final avgGpa = students.isEmpty
        ? 0.0
        : (students.map((s) => s.gpa).reduce((a, b) => a + b) /
            students.length);
    final supportCount = students.where((s) => s.supportPlan).length;
    final avgAttendance = students.isEmpty
        ? 0
        : (students.map((s) => s.attendanceRate).reduce((a, b) => a + b) /
                students.length)
            .round();

    if (!isDesktop) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildMobileKpiCard('Total Students', students.length.toString(),
                Icons.people, AppTheme.primaryColor, Theme.of(context)),
            const SizedBox(width: 12),
            _buildMobileKpiCard('Avg GPA', avgGpa.toStringAsFixed(2),
                Icons.school, Colors.green, Theme.of(context)),
            const SizedBox(width: 12),
            _buildMobileKpiCard('Avg Attendance', '$avgAttendance%',
                Icons.calendar_today, Colors.blue, Theme.of(context)),
            const SizedBox(width: 12),
            _buildMobileKpiCard('Support Plans', supportCount.toString(),
                Icons.psychology, Colors.purple, Theme.of(context)),
          ],
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 4,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 2.5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildKpiCard('Total Students', students.length.toString(),
            Icons.people, AppTheme.primaryColor, Theme.of(context)),
        _buildKpiCard('Avg GPA', avgGpa.toStringAsFixed(2), Icons.school,
            Colors.green, Theme.of(context)),
        _buildKpiCard('Avg Attendance', '$avgAttendance%', Icons.calendar_today,
            Colors.blue, Theme.of(context)),
        _buildKpiCard('Support Plans', supportCount.toString(),
            Icons.psychology, Colors.purple, Theme.of(context)),
      ],
    );
  }

  Widget _buildMobileKpiCard(
      String title, String value, IconData icon, Color color, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final displayIconColor = isDark ? Color.lerp(color, Colors.white, 0.4)! : color;
    final displayTint = isDark ? displayIconColor.withValues(alpha: 0.15) : color.withValues(alpha: 0.1);

    return Container(
      width: 170,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: displayTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: displayIconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.grey[400] : const Color(0xFF6B7280),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.titleLarge?.color ?? (isDark ? Colors.white : const Color(0xFF111827)),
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

  Widget _buildKpiCard(
      String title, String value, IconData icon, Color color, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.textTheme.bodySmall?.color)),
                Text(value,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(ThemeData theme, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: isDesktop ? 300 : double.infinity,
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search ID, Name...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: theme.cardColor,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onChanged: (val) => setState(() => _searchQuery = val),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildDropdown(
                  'All Grades',
                  [
                    'All Grades',
                    'Early Years',
                    '1',
                    '2',
                    '3',
                    '4',
                    '5',
                    '6',
                    '7',
                    '8',
                    '9',
                    '10',
                    '11',
                    '12'
                  ],
                  _selectedGrade,
                  (val) => setState(() => _selectedGrade = val!)),
              const SizedBox(width: 8),
              _buildDropdown(
                  'All GPAs',
                  ['All GPAs', 'GPA >= 3.0', 'GPA < 3.0'],
                  _selectedStatus,
                  (val) => setState(() => _selectedStatus = val!)),
              const SizedBox(width: 8),
              _buildDropdown(
                  'All Support',
                  ['All Support', 'Active Support', 'No Support'],
                  _selectedSupport,
                  (val) => setState(() => _selectedSupport = val!)),
              if (_selectedStudentIds.isNotEmpty) ...[
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  icon: const Icon(Icons.checklist),
                  label: Text('Bulk Actions (${_selectedStudentIds.length})'),
                  onPressed: () {},
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(String hint, List<String> options, String value,
      ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildStudentsList(
      List<Student> students, bool isDesktop, ThemeData theme) {
    if (students.isEmpty) {
      return Container(
        height: 300,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: theme.disabledColor),
            const SizedBox(height: 16),
            Text('No students found matching your filters.',
                style: theme.textTheme.titleMedium),
          ],
        ),
      );
    }

    if (!isDesktop) {
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: students.length,
        itemBuilder: (context, index) {
          final s = students[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.primaryColor.withAlpha(25),
                child: Text(s.initials,
                    style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold)),
              ),
              title: Text(s.fullName,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${s.id} · Grade ${s.grade}${s.section}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/students/${s.id}'),
            ),
          );
        },
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withAlpha(25)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          showCheckboxColumn: true,
          columns: const [
            DataColumn(label: Text('Student')),
            DataColumn(label: Text('ID')),
            DataColumn(label: Text('Grade & Class')),
            DataColumn(label: Text('GPA')),
            DataColumn(label: Text('Attendance')),
            DataColumn(label: Text('Support')),
            DataColumn(label: Text('Actions')),
          ],
          rows: students.map((s) {
            return DataRow(
              selected: _selectedStudentIds.contains(s.id),
              onSelectChanged: (selected) {
                setState(() {
                  if (selected == true) {
                    _selectedStudentIds.add(s.id);
                  } else {
                    _selectedStudentIds.remove(s.id);
                  }
                });
              },
              cells: [
                DataCell(
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: AppTheme.primaryColor.withAlpha(25),
                        child: Text(s.initials,
                            style: const TextStyle(
                                color: AppTheme.primaryColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(s.fullName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          Text(s.email,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: theme.textTheme.bodySmall?.color)),
                        ],
                      ),
                    ],
                  ),
                  onTap: () => context.push('/students/${s.id}'),
                ),
                DataCell(Text(s.id)),
                DataCell(Text('Grade ${s.grade}${s.section}')),
                DataCell(
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: s.gpa >= 3.0
                          ? Colors.green.withAlpha(25)
                          : Colors.orange.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      s.gpa.toStringAsFixed(2),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: s.gpa >= 3.0 ? Colors.green : Colors.orange,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: s.attendanceRate >= 90
                              ? Colors.green
                              : s.attendanceRate >= 80
                                  ? Colors.orange
                                  : Colors.red,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('${s.attendanceRate}%'),
                    ],
                  ),
                ),
                DataCell(
                  s.supportPlan
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.purple.withAlpha(25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text('Active Plan',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.purple,
                                  fontWeight: FontWeight.bold)),
                        )
                      : const Text('-'),
                ),
                DataCell(
                  Row(
                    children: [
                      IconButton(
                        icon:
                            const Icon(Icons.remove_red_eye_outlined, size: 20),
                        tooltip: 'View Profile',
                        onPressed: () => context.push('/students/${s.id}'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.more_vert, size: 20),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
