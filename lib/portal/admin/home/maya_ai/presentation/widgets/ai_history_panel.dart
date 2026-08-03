import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_history_model.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/providers/maya_ai_history_provider.dart';

class AiHistoryPanel extends ConsumerWidget {
  const AiHistoryPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyState = ref.watch(mayaAiHistoryProvider);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Bar
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.cardColor,
            border: Border(bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.15))),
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
                          color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.history, color: Color(0xFF3B82F6), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Activity & Audit Log',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: theme.textTheme.bodyLarge?.color,
                            ),
                          ),
                          Text(
                            'Complete chronological log of AI conversations, insight executions, and tool runs',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 20),
                    tooltip: 'Refresh History',
                    onPressed: () => ref.read(mayaAiHistoryProvider.notifier).loadHistory(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Filter Action: ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  _buildFilterChip(ref, theme, 'All Activity', null, historyState.selectedTypeFilter == null),
                  _buildFilterChip(ref, theme, 'Chat Sessions', AiHistoryType.chat, historyState.selectedTypeFilter == AiHistoryType.chat),
                  _buildFilterChip(ref, theme, 'Insight Actions', AiHistoryType.insight, historyState.selectedTypeFilter == AiHistoryType.insight),
                  _buildFilterChip(ref, theme, 'Workflow Tools', AiHistoryType.tool, historyState.selectedTypeFilter == AiHistoryType.tool),
                ],
              ),
            ],
          ),
        ),

        // List
        Expanded(
          child: historyState.isLoading
              ? const Center(child: CircularProgressIndicator())
              : historyState.filteredEntries.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.history_toggle_off, size: 48, color: theme.disabledColor),
                          const SizedBox(height: 12),
                          const Text('No recorded AI activity matching filters.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text('Activity log updates automatically upon tool execution or chat initiation.', style: TextStyle(fontSize: 13, color: theme.disabledColor)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(24),
                      itemCount: historyState.filteredEntries.length,
                      separatorBuilder: (ctx, index) => const Divider(height: 1),
                      itemBuilder: (ctx, index) {
                        final entry = historyState.filteredEntries[index];
                        return _buildHistoryTile(context, entry, theme);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(WidgetRef ref, ThemeData theme, String label, AiHistoryType? type, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : theme.textTheme.bodyMedium?.color)),
        selected: isSelected,
        selectedColor: const Color(0xFFDB8750),
        backgroundColor: theme.scaffoldBackgroundColor,
        onSelected: (_) => ref.read(mayaAiHistoryProvider.notifier).setTypeFilter(type),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildHistoryTile(BuildContext context, AiHistoryEntry entry, ThemeData theme) {
    IconData icon;
    Color color;
    String typeLabel;
    switch (entry.type) {
      case AiHistoryType.chat:
        icon = Icons.chat_bubble_outline;
        color = const Color(0xFF3B82F6);
        typeLabel = 'Chat Conversation';
        break;
      case AiHistoryType.insight:
        icon = Icons.insights;
        color = const Color(0xFFDB8750);
        typeLabel = 'Insight Execution';
        break;
      case AiHistoryType.tool:
        icon = Icons.handyman_outlined;
        color = Colors.green;
        typeLabel = 'Workflow Tool Run';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.title,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: theme.textTheme.bodyLarge?.color),
                    ),
                    Text(
                      DateFormat.yMMMd().add_jm().format(entry.timestamp),
                      style: TextStyle(fontSize: 12, color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                      child: Text(typeLabel, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
                    ),
                    const SizedBox(width: 10),
                    Icon(Icons.person_outline, size: 13, color: theme.textTheme.bodySmall?.color),
                    const SizedBox(width: 4),
                    Text(
                      entry.userName,
                      style: TextStyle(fontSize: 12, color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.8)),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: entry.status == AiHistoryStatus.completed ? Colors.green : Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      entry.status.name.toUpperCase(),
                      style: TextStyle(fontSize: 11, color: entry.status == AiHistoryStatus.completed ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                if (entry.details != null && entry.details!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    entry.details!,
                    style: TextStyle(fontSize: 13, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.85)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
