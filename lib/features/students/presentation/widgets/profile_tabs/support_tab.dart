import 'package:flutter/material.dart';
import '../../../data/models/student_model.dart';
import '../../../../../core/theme/app_theme.dart';

class SupportTab extends StatelessWidget {
  final StudentDetails details;
  const SupportTab({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plans = details.supportPlans;

    if (plans.isEmpty) {
      return Center(child: Text('No support plans found.', style: theme.textTheme.bodyLarge));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: plans.length,
      itemBuilder: (context, index) {
        final plan = plans[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: theme.dividerColor.withAlpha(25)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.purple.withAlpha(25),
                          child: const Icon(Icons.psychology, color: Colors.purple),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(plan.type, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            Text('ID: ${plan.id}', style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: plan.status == 'active' ? Colors.green.withAlpha(25) : Colors.grey.withAlpha(25),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        plan.status.toUpperCase(),
                        style: TextStyle(
                          color: plan.status == 'active' ? Colors.green : Colors.grey,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildSectionTitle('Goals', Icons.flag, theme),
                const SizedBox(height: 8),
                ...plan.goals.map((goal) => Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    children: [
                      const Icon(Icons.check, size: 16, color: AppTheme.primaryColor),
                      const SizedBox(width: 8),
                      Expanded(child: Text(goal, style: theme.textTheme.bodyMedium)),
                    ],
                  ),
                )),
                const SizedBox(height: 16),
                _buildSectionTitle('Accommodations', Icons.handshake, theme),
                const SizedBox(height: 8),
                ...plan.accommodations.map((acc) => Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    children: [
                      const Icon(Icons.check, size: 16, color: Colors.purple),
                      const SizedBox(width: 8),
                      Expanded(child: Text(acc, style: theme.textTheme.bodyMedium)),
                    ],
                  ),
                )),
                const SizedBox(height: 24),
                Divider(color: theme.dividerColor.withAlpha(25)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14, color: theme.textTheme.bodySmall?.color),
                    const SizedBox(width: 8),
                    Text('Next Review: ${plan.reviewDate}', style: theme.textTheme.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, ThemeData theme) {
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.textTheme.bodySmall?.color),
        const SizedBox(width: 8),
        Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
