import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/announcements/presentation/widgets/announcements_broadcast_header.dart';
import 'package:maya_flutter/portal/admin/home/announcements/presentation/widgets/announcements_publishing_feed.dart';

class AnnouncementsScreen extends ConsumerWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 1024; // Use tablet breakpoint

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AnnouncementsBroadcastHeader(isMobile: isMobile),
                  const SizedBox(height: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      child: AnnouncementsPublishingFeed(isMobile: isMobile),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
