import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/people/alumni/presentation/providers/alumni_provider.dart';

class AlumniDirectoryScreen extends ConsumerWidget {
  const AlumniDirectoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final alumniAsync = ref.watch(alumniListProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Alumni Directory & Giving'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: alumniAsync.when(
        data: (alumni) {
          final totalDonations =
              alumni.fold<double>(0, (sum, a) => sum + a.totalDonations);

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
                        'Alumni Network',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          // TODO: Export alumni data
                        },
                        icon: const Icon(Icons.download),
                        label: const Text('Export Directory'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 4,
                    color: AppTheme.primaryColor.withValues(alpha: 0.05),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Alumni in Network',
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 16)),
                                const SizedBox(height: 8),
                                Text(alumni.length.toString(),
                                    style: theme.textTheme.headlineLarge
                                        ?.copyWith(
                                            fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          Container(
                              width: 1,
                              height: 60,
                              color: Colors.grey.withValues(alpha: 0.3)),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 32.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Total Lifetime Donations',
                                      style: TextStyle(
                                          color: Colors.grey, fontSize: 16)),
                                  const SizedBox(height: 8),
                                  Text('\$${totalDonations.toStringAsFixed(2)}',
                                      style: theme.textTheme.headlineLarge
                                          ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.green)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: alumni.length > 7 ? 7 : alumni.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final person = alumni[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          leading: CircleAvatar(
                            backgroundColor:
                                AppTheme.primaryColor.withValues(alpha: 0.1),
                            child: const Icon(Icons.school,
                                color: AppTheme.primaryColor),
                          ),
                          title: Text(person.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text('Class of ${person.graduationYear}'),
                              Text(
                                  '${person.currentUniversity} • ${person.careerField}',
                                  style: const TextStyle(color: Colors.grey)),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                  '\$${person.totalDonations.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                      fontSize: 16)),
                              const Text('Donated',
                                  style: TextStyle(
                                      color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                          onTap: () {
                            // TODO: Open detailed alumni profile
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
        error: (e, st) => Center(child: Text('Error loading alumni: $e')),
      ),
    );
  }
}
