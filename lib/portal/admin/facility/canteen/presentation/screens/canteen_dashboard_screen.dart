import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/facility/canteen/presentation/providers/canteen_provider.dart';

class CanteenDashboardScreen extends ConsumerWidget {
  const CanteenDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final plansAsync = ref.watch(allMealPlansProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Canteen & Meal Management'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: plansAsync.when(
        data: (plans) {
          final fullBoardCount =
              plans.where((p) => p.planType == 'Full Board').length;
          final payAsYouGoCount =
              plans.where((p) => p.planType == 'Pay As You Go').length;
          final lunchOnlyCount =
              plans.where((p) => p.planType == 'Lunch Only').length;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: ListView(
                padding: const EdgeInsets.all(24.0),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Cafeteria Analytics',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          // TODO: Export meal plan report
                        },
                        icon: const Icon(Icons.download),
                        label: const Text('Export Report'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _buildStatCard(
                          'Full Board Plans',
                          fullBoardCount.toString(),
                          Colors.green,
                          Icons.restaurant,
                          theme),
                      const SizedBox(width: 16),
                      _buildStatCard(
                          'Lunch Only Plans',
                          lunchOnlyCount.toString(),
                          Colors.orange,
                          Icons.lunch_dining,
                          theme),
                      const SizedBox(width: 16),
                      _buildStatCard(
                          'Pay As You Go',
                          payAsYouGoCount.toString(),
                          Colors.blue,
                          Icons.account_balance_wallet,
                          theme),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Student Meal Plans',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: plans.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final plan = plans[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor:
                                AppTheme.primaryColor.withValues(alpha: 0.1),
                            child: const Icon(Icons.person,
                                color: AppTheme.primaryColor),
                          ),
                          title: Text(plan.studentName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text('Plan: ${plan.planType}'),
                              if (plan.dietaryRestrictions.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: Text(
                                    'Dietary: ${plan.dietaryRestrictions.join(', ')}',
                                    style: const TextStyle(
                                        color: Colors.red, fontSize: 12),
                                  ),
                                ),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '\$${plan.balance.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: plan.balance < 10 &&
                                          plan.planType == 'Pay As You Go'
                                      ? Colors.red
                                      : Colors.green,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text('Balance',
                                  style: TextStyle(
                                      fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                          onTap: () {
                            context.go('/students/${plan.studentId}');
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error loading meal plans: $e')),
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, Color color, IconData icon, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final displayIconColor = isDark ? Color.lerp(color, Colors.white, 0.4)! : color;
    final displayTint = isDark ? displayIconColor.withValues(alpha: 0.15) : color.withValues(alpha: 0.1);

    return Expanded(
      child: Container(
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
      ),
    );
  }
}
