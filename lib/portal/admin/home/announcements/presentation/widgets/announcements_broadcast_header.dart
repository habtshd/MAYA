import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/home/announcements/presentation/providers/announcements_provider.dart';

class AnnouncementsBroadcastHeader extends ConsumerWidget {
  const AnnouncementsBroadcastHeader({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final notifier = ref.read(announcementsProvider.notifier);
    final state = ref.watch(announcementsProvider);

    final content = [
      Expanded(
        flex: isMobile ? 0 : 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Broadcast Center', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Publish and manage communications across the organization', style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey)),
          ],
        ),
      ),
      if (isMobile) const SizedBox(height: 24),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: isMobile ? WrapAlignment.start : WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: theme.dividerColor.withAlpha(25)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: state.statusFilter,
                icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                items: ['All', 'Published', 'Scheduled', 'Draft', 'Archived'].map((String val) {
                  return DropdownMenuItem<String>(value: val, child: Text(val));
                }).toList(),
                onChanged: (val) {
                  if (val != null) notifier.setStatusFilter(val);
                },
              ),
            ),
          ),
          Container(
            width: isMobile ? double.infinity : 200,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: theme.dividerColor.withAlpha(25)),
            ),
            child: TextField(
              decoration: const InputDecoration(
                icon: Icon(Icons.search, color: Colors.grey, size: 20),
                hintText: 'Search broadcasts...',
                border: InputBorder.none,
              ),
              onChanged: notifier.setSearchQuery,
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => context.push('/announcements/create'),
            icon: const Icon(Icons.campaign),
            label: const Text('New Broadcast'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
          ),
        ],
      ),
    ];

    if (isMobile) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: content);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: content);
  }
}
