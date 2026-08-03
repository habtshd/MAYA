import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/service/communication/presentation/providers/communications_provider.dart';

class ConversationDetailsPanel extends ConsumerWidget {
  const ConversationDetailsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(communicationsProvider);
    final conversationsAsync = ref.watch(conversationsStreamProvider);

    if (state.selectedConversationId == null || state.selectedConversationId!.isEmpty) {
      return const SizedBox();
    }

    final conversation = conversationsAsync.valueOrNull?.firstWhere((c) => c.id == state.selectedConversationId);
    if (conversation == null) return const SizedBox();

    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(left: BorderSide(color: theme.dividerColor.withAlpha(25))),
      ),
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.blue,
                  child: Text(conversation.name.substring(0, 1), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 16),
                Text(conversation.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text(conversation.type, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 16),
          Text('Participants', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          if (conversation.participants.isEmpty)
            const Text('No participants listed.', style: TextStyle(color: Colors.grey))
          else
            ...conversation.participants.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  CircleAvatar(radius: 16, backgroundColor: Colors.grey.withAlpha(50), child: const Icon(Icons.person, size: 16, color: Colors.grey)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(p.role, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            )),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          Text('Shared Media & Files', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Text('No files shared yet.', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
