import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/parent/data/models/parent_model.dart';
import 'package:maya_flutter/portal/parent/presentation/providers/parent_provider.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';

class ParentsDirectoryScreen extends ConsumerStatefulWidget {
  const ParentsDirectoryScreen({super.key});

  @override
  ConsumerState<ParentsDirectoryScreen> createState() =>
      _ParentsDirectoryScreenState();
}

class _ParentsDirectoryScreenState
    extends ConsumerState<ParentsDirectoryScreen> {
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

    final parents = ref.watch(filteredParentsProvider);
    final filterState = ref.watch(parentFilterProvider);
    final filterNotifier = ref.read(parentFilterProvider.notifier);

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
                      _buildActiveFilters(filterState, filterNotifier, theme),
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
                  child: parents.isEmpty && filterState.searchQuery.isNotEmpty
                      ? _buildEmptyState(theme)
                      : isMobile
                          ? _buildMobileCardView(parents.take(7).toList(), theme)
                          : _buildDetailedTable(parents.take(7).toList(), filterState,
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
          Text('Parents',
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
              'Manage parents and guardians connected to ${ref.watch(tenantProvider).name} students.',
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => context.go('/parents/add'),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Parent'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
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
              Text('Parents',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                  'Manage parents and guardians connected to ${ref.watch(tenantProvider).name} students.',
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
              onPressed: () => context.go('/parents/add'),
              icon: const Icon(Icons.add),
              label: const Text('Add Parent'),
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
    final parentsState = ref.watch(parentsProvider);
    final parents = parentsState.parents;

    // Fallback if loading
    if (parents.isEmpty) return const SizedBox();

    final totalParents = parents.length;
    final studentFamilies =
        parents.where((p) => p.connectedStudents.isNotEmpty).length;
    final multipleChild =
        parents.where((p) => p.connectedStudents.length > 1).length;
    final emergencies = parents.where((p) => p.isEmergencyContact).length;

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _summaryCard('Total Parents', '$totalParents', Icons.family_restroom, AppTheme.primaryColor, theme, isMobile),
        _summaryCard('Student Families', '$studentFamilies', Icons.people_outline, Colors.green, theme, isMobile),
        _summaryCard('Multiple-Child Families', '$multipleChild', Icons.escalator_warning, Colors.blue, theme, isMobile),
        _summaryCard('Emergency Contacts', '$emergencies', Icons.contact_phone_outlined, Colors.orange, theme, isMobile),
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

  Widget _buildSearchAndFilters(ParentFilterState filterState,
      ParentFilterNotifier notifier, ThemeData theme, bool isMobile) {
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
                hintText: 'Search parents, students, phone, or email...',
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
                  value: filterState.relationFilter,
                  hint: const Text('Relationship'),
                  icon: const Icon(Icons.keyboard_arrow_down),
                  items: ['Mother', 'Father', 'Guardian'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: notifier.updateRelationFilter,
                ),
              ),
            ),
          ),
        if (!isMobile) const SizedBox(width: 12),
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
                  value: filterState.gradeFilter,
                  hint: const Text('Grade'),
                  icon: const Icon(Icons.keyboard_arrow_down),
                  items: ['Grade 5', 'Grade 6', 'Grade 7', 'Grade 8', 'Grade 9']
                      .map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: notifier.updateGradeFilter,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActiveFilters(ParentFilterState filterState,
      ParentFilterNotifier notifier, ThemeData theme) {
    final activeFilters = <Widget>[];

    if (filterState.relationFilter != null) {
      activeFilters.add(_buildFilterChip(
          'Relation: ${filterState.relationFilter}',
          () => notifier.updateRelationFilter(null)));
    }
    if (filterState.gradeFilter != null) {
      activeFilters.add(_buildFilterChip('Grade: ${filterState.gradeFilter}',
          () => notifier.updateGradeFilter(null)));
    }
    if (filterState.classFilter != null) {
      activeFilters.add(_buildFilterChip('Class: ${filterState.classFilter}',
          () => notifier.updateClassFilter(null)));
    }

    if (activeFilters.isEmpty) return const SizedBox();

    return Row(
      children: [
        const Text('Active Filters:',
            style: TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(width: 12),
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...activeFilters,
              TextButton(
                onPressed: notifier.clearAllFilters,
                child: const Text('Clear All', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, VoidCallback onDeleted) {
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
      List<ParentModel> parents,
      ParentFilterState filterState,
      ParentFilterNotifier notifier,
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
            constraints: const BoxConstraints(minWidth: 1200),
            child: DataTable(
              headingRowColor:
                  WidgetStateProperty.all(theme.scaffoldBackgroundColor),
              dataRowMinHeight: 80,
              dataRowMaxHeight: 120, // Give space for multiple stacked students
              horizontalMargin: 24,
              columnSpacing: 24,
              dividerThickness: 0.5,
              sortColumnIndex:
                  filterState.sortBy == 'name' ? 0 : 2, // simple mapping
              sortAscending: filterState.sortAscending,
              columns: [
                DataColumn(
                    label: const Text('Parent / Guardian',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    onSort: (i, b) => notifier.toggleSort('name')),
                const DataColumn(
                    label: Text('Relationship',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(
                    label: const Text('Connected Students',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    onSort: (i, b) => notifier.toggleSort('students')),
                if (!isTablet)
                  const DataColumn(
                      label: Text('Contact',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                if (!isTablet)
                  const DataColumn(
                      label: Text('Preference',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('')), // Actions
              ],
              rows: parents.map((parent) {
                return DataRow(
                  cells: [
                    DataCell(
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor:
                                AppTheme.primaryColor.withAlpha(25),
                            child: Text(parent.initials,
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
                              Text(parent.fullName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              Text(parent.id, style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ],
                      ),
                    ),
                    DataCell(Text(parent.relation)),
                    DataCell(
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: parent.connectedStudents
                              .take(2)
                              .map((student) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(student.fullName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w500)),
                                  Text(
                                      '${student.grade} • ${student.className}',
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                            );
                          }).toList()
                            ..addAll(parent.connectedStudents.length > 2
                                ? [
                                    Padding(
                                        padding: EdgeInsets.zero,
                                        child: Text(
                                            '+${parent.connectedStudents.length - 2} more',
                                            style: const TextStyle(
                                                color: AppTheme.primaryColor,
                                                fontSize: 12)))
                                  ]
                                : []),
                        ),
                      ),
                    ),
                    if (!isTablet)
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (parent.phone.isNotEmpty)
                              Text('📞 ${parent.phone}',
                                  style: const TextStyle(fontSize: 13)),
                            if (parent.email.isNotEmpty)
                              Text('✉ ${parent.email}',
                                  style: const TextStyle(
                                      fontSize: 13, color: Colors.blue)),
                          ],
                        ),
                      ),
                    if (!isTablet)
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.withAlpha(20),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(parent.communicationPreference,
                              style: const TextStyle(fontSize: 12)),
                        ),
                      ),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                              onPressed: () =>
                                  context.go('/parents/${parent.id}'),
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

  Widget _buildMobileCardView(List<ParentModel> parents, ThemeData theme) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: parents.length,
      itemBuilder: (context, index) {
        final parent = parents[index];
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
                      child: Text(parent.initials,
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
                          Text(parent.fullName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('${parent.relation} • ${parent.id}',
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Children',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 8),
                ...parent.connectedStudents.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.fullName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500)),
                          Text('${s.grade} • ${s.className}',
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    )),
                const Divider(height: 24),
                if (parent.phone.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('📞 ${parent.phone}'),
                  ),
                if (parent.email.isNotEmpty)
                  Text('✉ ${parent.email}',
                      style: const TextStyle(color: Colors.blue)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: () => context.go('/parents/${parent.id}'),
                      icon: const Icon(Icons.person, size: 18),
                      label: const Text('View Parent'),
                    ),
                    IconButton(
                        icon: const Icon(Icons.more_vert), onPressed: () {}),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(48),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.people_outline, size: 64, color: theme.dividerColor),
          const SizedBox(height: 16),
          Text('No parents found',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Try adjusting your search or filters.',
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () =>
                    ref.read(parentFilterProvider.notifier).clearAllFilters(),
                child: const Text('Clear Filters'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () => context.go('/parents/add'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white),
                child: const Text('Add Parent'),
              ),
            ],
          )
        ],
      ),
    );
  }
}
