import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/facility/canteen/presentation/providers/canteen_provider.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';

class StudentCanteenTab extends ConsumerWidget {
  final String studentId;

  const StudentCanteenTab({super.key, required this.studentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(studentMealPlanProvider(studentId));

    return planAsync.when(
      data: (plan) {
        if (plan == null) {
          return const Center(
              child: Text('No meal plan found for this student.'));
        }

        return ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Colors.orange,
                          child: Icon(Icons.restaurant, color: Colors.white),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Current Plan: ${plan.planType}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                        ),
                        Text(
                          '\$${plan.balance.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                            color: plan.balance < 10 &&
                                    plan.planType == 'Pay As You Go'
                                ? Colors.red
                                : Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('Dietary Restrictions',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    if (plan.dietaryRestrictions.isEmpty)
                      const Text('None')
                    else
                      Wrap(
                        spacing: 8,
                        children: plan.dietaryRestrictions.map((r) {
                          return Chip(
                            label: Text(r,
                                style: const TextStyle(color: Colors.white)),
                            backgroundColor: Colors.red.shade400,
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            // TODO: Add funds
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Funds'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        TextButton.icon(
                          onPressed: () {
                            // TODO: Change Plan
                          },
                          icon: const Icon(Icons.edit),
                          label: const Text('Change Plan'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Error loading meal plan: $e')),
    );
  }
}
