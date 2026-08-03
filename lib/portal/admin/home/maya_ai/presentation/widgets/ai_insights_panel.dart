import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_insight_model.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/providers/maya_ai_insights_provider.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/providers/maya_ai_chat_provider.dart';

class AiInsightsPanel extends ConsumerWidget {
  final Function(String query)? onExecuteInChat;

  const AiInsightsPanel({super.key, this.onExecuteInChat});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsState = ref.watch(mayaAiInsightsProvider);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Bar & Filters
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.cardColor,
            border: Border(
                bottom: BorderSide(
                    color: theme.dividerColor.withValues(alpha: 0.15))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF3B82F6).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.insights,
                            color: Color(0xFF3B82F6), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Diagnostic Insights',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: theme.textTheme.bodyLarge?.color,
                            ),
                          ),
                          Text(
                            'Real-time anomalies, risks, and proactive recommendations',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.textTheme.bodySmall?.color
                                  ?.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 20),
                    tooltip: 'Refresh Insights',
                    onPressed: () => ref
                        .read(mayaAiInsightsProvider.notifier)
                        .loadInsights(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    const Text('Priority: ',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 6),
                    _buildPriorityChip(ref, theme, 'All', null,
                        insightsState.selectedPriorityFilter == null),
                    _buildPriorityChip(
                        ref,
                        theme,
                        'High Priority',
                        AiInsightPriority.high,
                        insightsState.selectedPriorityFilter ==
                            AiInsightPriority.high,
                        color: Colors.red),
                    _buildPriorityChip(
                        ref,
                        theme,
                        'Medium Priority',
                        AiInsightPriority.medium,
                        insightsState.selectedPriorityFilter ==
                            AiInsightPriority.medium,
                        color: const Color(0xFFDB8750)),
                    _buildPriorityChip(
                        ref,
                        theme,
                        'Low Priority',
                        AiInsightPriority.low,
                        insightsState.selectedPriorityFilter ==
                            AiInsightPriority.low,
                        color: const Color(0xFF3B82F6)),
                    const SizedBox(width: 16),
                    const Text('Category: ',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 6),
                    _buildCategoryChip(ref, theme, 'All Categories', null,
                        insightsState.selectedCategoryFilter == null),
                    _buildCategoryChip(
                        ref,
                        theme,
                        'Academic',
                        AiInsightCategory.academic,
                        insightsState.selectedCategoryFilter ==
                            AiInsightCategory.academic),
                    _buildCategoryChip(
                        ref,
                        theme,
                        'Attendance',
                        AiInsightCategory.attendance,
                        insightsState.selectedCategoryFilter ==
                            AiInsightCategory.attendance),
                    _buildCategoryChip(
                        ref,
                        theme,
                        'Financial',
                        AiInsightCategory.financial,
                        insightsState.selectedCategoryFilter ==
                            AiInsightCategory.financial),
                    _buildCategoryChip(
                        ref,
                        theme,
                        'Operations',
                        AiInsightCategory.operations,
                        insightsState.selectedCategoryFilter ==
                            AiInsightCategory.operations),
                  ],
                ),
              ),
            ],
          ),
        ),

        // List of Insights
        Expanded(
          child: insightsState.isLoading
              ? const Center(child: CircularProgressIndicator())
              : insightsState.filteredInsights.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 48,
                              color: Colors.green.withValues(alpha: 0.6)),
                          const SizedBox(height: 12),
                          const Text(
                              'No insights requiring attention right now.',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(
                              'All systems operating normally under current filters.',
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey[600])),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(24),
                      itemCount: insightsState.filteredInsights.length,
                      itemBuilder: (ctx, index) {
                        final insight = insightsState.filteredInsights[index];
                        return _buildInsightCard(context, ref, insight, theme);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildPriorityChip(WidgetRef ref, ThemeData theme, String label,
      AiInsightPriority? priority, bool isSelected,
      {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label,
            style: TextStyle(
                fontSize: 11,
                color: isSelected
                    ? Colors.white
                    : theme.textTheme.bodyMedium?.color)),
        selected: isSelected,
        selectedColor: color ?? const Color(0xFF3B82F6),
        backgroundColor: theme.scaffoldBackgroundColor,
        onSelected: (_) => ref
            .read(mayaAiInsightsProvider.notifier)
            .setPriorityFilter(priority),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      ),
    );
  }

  Widget _buildCategoryChip(WidgetRef ref, ThemeData theme, String label,
      AiInsightCategory? category, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label,
            style: TextStyle(
                fontSize: 11,
                color: isSelected
                    ? Colors.white
                    : theme.textTheme.bodyMedium?.color)),
        selected: isSelected,
        selectedColor: const Color(0xFFDB8750),
        backgroundColor: theme.scaffoldBackgroundColor,
        onSelected: (_) => ref
            .read(mayaAiInsightsProvider.notifier)
            .setCategoryFilter(category),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      ),
    );
  }

  Widget _buildInsightCard(
      BuildContext context, WidgetRef ref, AiInsight insight, ThemeData theme) {
    final color = insight.priority == AiInsightPriority.high
        ? Colors.red
        : insight.priority == AiInsightPriority.medium
            ? const Color(0xFFDB8750)
            : const Color(0xFF3B82F6);

    final priorityLabel = insight.priority == AiInsightPriority.high
        ? 'HIGH PRIORITY'
        : insight.priority == AiInsightPriority.medium
            ? 'MEDIUM PRIORITY'
            : 'LOW PRIORITY';

    final isActioned = insight.status == AiInsightStatus.actioned;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: isActioned ? 0.2 : 0.4),
          width: isActioned ? 1.0 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          insight.priority == AiInsightPriority.high
                              ? Icons.error_outline
                              : insight.priority == AiInsightPriority.medium
                                  ? Icons.warning_amber_rounded
                                  : Icons.info_outline,
                          size: 14,
                          color: color,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          priorityLabel,
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: color),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: theme.dividerColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      insight.category.name.toUpperCase(),
                      style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  if (insight.relatedEntity != null) ...[
                    Icon(Icons.label_outline,
                        size: 14, color: theme.textTheme.bodySmall?.color),
                    const SizedBox(width: 4),
                    Text(
                      insight.relatedEntity!,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: theme.textTheme.bodySmall?.color),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Text(
                    DateFormat.MMMd().format(insight.dateGenerated),
                    style: TextStyle(
                        fontSize: 11,
                        color: theme.textTheme.bodySmall?.color
                            ?.withValues(alpha: 0.6)),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16, color: Colors.grey),
                    tooltip: 'Dismiss Insight',
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(4),
                    onPressed: () => ref
                        .read(mayaAiInsightsProvider.notifier)
                        .dismissInsight(insight.id),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            insight.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            insight.explanation,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline, color: color, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Recommended Action: ${insight.recommendedAction}',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (isActioned)
                const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 16),
                    SizedBox(width: 6),
                    Text('Action Triggered',
                        style: TextStyle(
                            color: Colors.green,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                    SizedBox(width: 16),
                  ],
                ),
              OutlinedButton.icon(
                icon: const Icon(Icons.chat_outlined, size: 16),
                label: const Text('Discuss in MayaAI Chat',
                    style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF3B82F6),
                  side: const BorderSide(color: Color(0xFF3B82F6)),
                ),
                onPressed: () {
                  final prompt =
                      'Tell me more about this insight: "${insight.title}". Recommended action is "${insight.recommendedAction}". How should I proceed?';
                  ref.read(mayaAiChatProvider.notifier).sendMessage(prompt);
                  if (onExecuteInChat != null) {
                    onExecuteInChat!(prompt);
                  }
                },
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                icon:
                    Icon(isActioned ? Icons.check : Icons.play_arrow, size: 16),
                label: Text(isActioned ? 'Re-execute Action' : 'Execute Action',
                    style: const TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  ref
                      .read(mayaAiInsightsProvider.notifier)
                      .markActioned(insight.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Action triggered: ${insight.recommendedAction}'),
                      backgroundColor: color,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
