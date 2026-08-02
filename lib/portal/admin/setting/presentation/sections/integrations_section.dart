import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/providers/settings_provider.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/widgets/settings_card.dart';

class IntegrationsSection extends ConsumerWidget {
  const IntegrationsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);
    final integrations = state.integrations;
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsCard(
          title: 'Platform Integrations',
          subtitle: 'Connect Maya with third-party services and platforms.',
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 400,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              mainAxisExtent: 180,
            ),
            itemCount: integrations.length,
            itemBuilder: (context, index) {
              final intg = integrations[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: intg.isConnected
                          ? const Color(0xFFDB8750)
                          : theme.dividerColor.withValues(alpha: 0.2)),
                  boxShadow: intg.isConnected
                      ? [
                          BoxShadow(
                              color: const Color(0xFFDB8750)
                                  .withValues(alpha: 0.1),
                              blurRadius: 8)
                        ]
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: theme.dividerColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(intg.category,
                              style: const TextStyle(
                                  fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: intg.isConnected
                                ? Colors.green.withValues(alpha: 0.1)
                                : Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: intg.isConnected
                                          ? Colors.green
                                          : Colors.grey)),
                              const SizedBox(width: 6),
                              Text(
                                  intg.isConnected
                                      ? 'Connected'
                                      : 'Disconnected',
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: intg.isConnected
                                          ? Colors.green
                                          : Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(intg.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(intg.description,
                        style: TextStyle(
                            fontSize: 12,
                            color: theme.textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.7)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const Spacer(),
                    Row(
                      children: [
                        if (intg.isConnected && intg.lastSync != null)
                          Text('Last sync: ${intg.lastSync}',
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.grey))
                        else
                          const SizedBox(),
                        const Spacer(),
                        TextButton(
                          onPressed: () => notifier.toggleIntegration(intg.id),
                          style: TextButton.styleFrom(
                            foregroundColor: intg.isConnected
                                ? Colors.red
                                : const Color(0xFFDB8750),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            minimumSize: Size.zero,
                          ),
                          child: Text(
                              intg.isConnected ? 'Disconnect' : 'Connect',
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
