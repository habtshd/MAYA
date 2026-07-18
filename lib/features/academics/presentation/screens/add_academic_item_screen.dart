import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';

class AddAcademicItemScreen extends StatelessWidget {
  const AddAcademicItemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    final isTablet = MediaQuery.of(context).size.width >= 768 && !isDesktop;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Add Academic Item'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                Text('Add Academic Item',
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Choose what you would like to create',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: Colors.grey)),
                const SizedBox(height: 48),
                Wrap(
                  spacing: 24,
                  runSpacing: 24,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildSelectionCard(
                      context,
                      title: 'Academic Year',
                      description: 'Organize the school\'s academic calendar.',
                      icon: Icons.calendar_today,
                      route: '/academics/add/year',
                      width: isDesktop || isTablet ? 370 : double.infinity,
                    ),
                    _buildSelectionCard(
                      context,
                      title: 'Term',
                      description: 'Create an academic period within a year.',
                      icon: Icons.timelapse,
                      route: '/academics/add/term',
                      width: isDesktop || isTablet ? 370 : double.infinity,
                    ),
                    _buildSelectionCard(
                      context,
                      title: 'Curriculum',
                      description: 'Configure an academic model.',
                      icon: Icons.menu_book,
                      route: '/academics/add/curriculum',
                      width: isDesktop || isTablet ? 370 : double.infinity,
                    ),
                    _buildSelectionCard(
                      context,
                      title: 'Grade Level',
                      description: 'Add a school level.',
                      icon: Icons.school,
                      route: '/academics/add/grade',
                      width: isDesktop || isTablet ? 370 : double.infinity,
                    ),
                    _buildSelectionCard(
                      context,
                      title: 'Subject',
                      description: 'Create a course subject.',
                      icon: Icons.auto_stories,
                      route: '/academics/add/subject',
                      width: isDesktop || isTablet ? 370 : double.infinity,
                    ),
                    _buildSelectionCard(
                      context,
                      title: 'Assessment',
                      description: 'Measure student learning.',
                      icon: Icons.fact_check,
                      route: '/academics/add/assessment',
                      width: isDesktop || isTablet ? 370 : double.infinity,
                    ),
                    _buildSelectionCard(
                      context,
                      title: 'Grading Scale',
                      description:
                          'Configure how academic performance is measured.',
                      icon: Icons.leaderboard,
                      route: '/academics/add/grading_scale',
                      width: isDesktop || isTablet ? 764 : double.infinity,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionCard(BuildContext context,
      {required String title,
      required String description,
      required IconData icon,
      required String route,
      required double width}) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: () => context.push(route),
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        width: width,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withAlpha(20)),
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
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppTheme.primaryColor, size: 28),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(description,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Icon(Icons.arrow_forward_ios,
                size: 16, color: Colors.grey.withAlpha(100)),
          ],
        ),
      ),
    );
  }
}
