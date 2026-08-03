import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/home/announcements/data/models/announcement_model.dart';
import 'package:maya_flutter/portal/admin/home/announcements/presentation/providers/announcements_provider.dart';

class AnnouncementsPublishingFeed extends ConsumerWidget {
  const AnnouncementsPublishingFeed({super.key, required this.isMobile});
  final bool isMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(announcementsProvider);
    final theme = Theme.of(context);
    final announcements = ref.read(announcementsProvider.notifier).filteredAnnouncements;

    if (state.isLoading && announcements.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
    }

    // Split into featured (urgent/important & published) and normal timeline
    final featured = announcements.where((a) => (a.priority == 'Urgent' || a.priority == 'Important') && a.status == 'Published').toList();
    final timeline = announcements.where((a) => !featured.contains(a)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (state.analytics != null) ...[
          _buildMetricsOverview(context, state.analytics!),
          const SizedBox(height: 32),
        ],
        if (featured.isNotEmpty) ...[
          Text('Featured Broadcasts', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.red)),
          const SizedBox(height: 16),
          ...featured.map((a) => _buildAnnouncementCard(context, a, isFeatured: true)),
          const SizedBox(height: 32),
        ],
        if (timeline.isNotEmpty) ...[
          Text('Publishing Timeline', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...timeline.map((a) => _buildAnnouncementCard(context, a, isFeatured: false)),
        ],
        if (announcements.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  Icon(Icons.campaign, size: 48, color: Colors.grey.withAlpha(100)),
                  const SizedBox(height: 16),
                  Text('No broadcasts found', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMetricsOverview(BuildContext context, AnnouncementAnalytics analytics) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildPill(context, 'Total', analytics.totalAnnouncements.toString(), Colors.blue),
          const SizedBox(width: 12),
          _buildPill(context, 'Published', analytics.published.toString(), Colors.green),
          const SizedBox(width: 12),
          _buildPill(context, 'Scheduled', analytics.scheduled.toString(), Colors.orange),
          const SizedBox(width: 12),
          _buildPill(context, 'Drafts', analytics.drafts.toString(), Colors.grey),
        ],
      ),
    );
  }

  Widget _buildPill(BuildContext context, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(50)),
      ),
      child: Row(
        children: [
          Text('$label: ', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildAnnouncementCard(BuildContext context, Announcement announcement, {required bool isFeatured}) {
    final theme = Theme.of(context);
    final isPublished = announcement.status == 'Published';
    
    return InkWell(
      onTap: () => context.push('/announcements/${announcement.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isFeatured ? Colors.red.withAlpha(50) : theme.dividerColor.withAlpha(25), width: isFeatured ? 2 : 1),
          boxShadow: isFeatured ? [BoxShadow(color: Colors.red.withAlpha(10), blurRadius: 10, offset: const Offset(0, 4))] : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: theme.primaryColor.withAlpha(20), borderRadius: BorderRadius.circular(8)),
                        child: Text(announcement.audience, style: TextStyle(color: theme.primaryColor, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      _buildStatusChip(announcement.status),
                      if (announcement.priority != 'Normal')
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.red.withAlpha(20), borderRadius: BorderRadius.circular(8)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.local_fire_department, color: Colors.red, size: 12),
                              const SizedBox(width: 4),
                              Text(announcement.priority, style: const TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  announcement.publishedDate != null 
                      ? DateFormat('MMM d, yyyy').format(announcement.publishedDate!) 
                      : announcement.scheduledDate != null 
                          ? 'Scheduled: ${DateFormat('MMM d').format(announcement.scheduledDate!)}'
                          : 'Draft',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(announcement.title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              announcement.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      CircleAvatar(radius: 12, backgroundColor: Colors.grey.withAlpha(50), child: const Icon(Icons.person, size: 16, color: Colors.grey)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('${announcement.author} (${announcement.authorRole})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ),
                if (isPublished) ...[
                  const SizedBox(width: 16),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.visibility_outlined, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('${announcement.readPercentage.toInt()}% Read', style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 16),
                      const Icon(Icons.touch_app_outlined, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('${announcement.engagementRate.toInt()}% Engaged', style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'Published': color = Colors.green; break;
      case 'Scheduled': color = Colors.orange; break;
      case 'Archived': color = Colors.grey; break;
      default: color = Colors.blueGrey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(8)),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10)),
    );
  }
}
