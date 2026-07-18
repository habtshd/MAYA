import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/announcements_broadcast_header.dart';
import '../widgets/announcements_publishing_feed.dart';

class AnnouncementsScreen extends ConsumerWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 1024; // Use tablet breakpoint

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnnouncementsBroadcastHeader(isMobile: isMobile),
              const SizedBox(height: 24),
              Expanded(
                child: isMobile
                    ? SingleChildScrollView(child: AnnouncementsPublishingFeed(isMobile: isMobile))
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 4,
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(right: BorderSide(color: theme.dividerColor.withAlpha(25))),
                              ),
                              padding: const EdgeInsets.only(right: 24.0),
                              child: SingleChildScrollView(
                                child: AnnouncementsPublishingFeed(isMobile: false),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 6,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 24.0),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.campaign_outlined, size: 64, color: theme.dividerColor.withAlpha(50)),
                                    const SizedBox(height: 16),
                                    Text('Select an announcement to view details', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
