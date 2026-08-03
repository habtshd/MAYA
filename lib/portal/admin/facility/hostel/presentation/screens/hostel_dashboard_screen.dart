import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/facility/hostel/presentation/providers/hostel_provider.dart';

class HostelDashboardScreen extends ConsumerWidget {
  const HostelDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final hostelsAsync = ref.watch(hostelsProvider);
    final roomsAsync = ref.watch(roomsProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Hostel & Dormitory Management'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: hostelsAsync.when(
        data: (hostels) {
          return roomsAsync.when(
            data: (rooms) {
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
                            'Hostels Overview',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              // TODO: Add new hostel logic
                            },
                            icon: const Icon(Icons.add_business),
                            label: const Text('Add Hostel'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 400,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 1.5,
                        ),
                        itemCount: hostels.length,
                        itemBuilder: (context, index) {
                          final hostel = hostels[index];
                          final hostelRooms = rooms
                              .where((r) => r.hostelId == hostel.id)
                              .toList();
                          final totalOccupants = hostelRooms.fold<int>(
                              0,
                              (sum, room) =>
                                  sum + room.currentOccupants.length);

                          return Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                context.go('/hostels/${hostel.id}');
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor:
                                              hostel.gender == 'Girls'
                                                  ? Colors.pink.shade100
                                                  : hostel.gender == 'Boys'
                                                      ? Colors.blue.shade100
                                                      : Colors.purple.shade100,
                                          child: Icon(
                                            Icons.apartment,
                                            color: hostel.gender == 'Girls'
                                                ? Colors.pink
                                                : hostel.gender == 'Boys'
                                                    ? Colors.blue
                                                    : Colors.purple,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            hostel.name,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        _buildStat(
                                            'Occupancy',
                                            '$totalOccupants / ${hostel.capacity}',
                                            theme),
                                        _buildStat('Rooms',
                                            '${hostelRooms.length}', theme),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Text('Warden: ${hostel.wardenName}',
                                        style: const TextStyle(
                                            color: Colors.grey)),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error loading rooms: $e')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error loading hostels: $e')),
      ),
    );
  }

  Widget _buildStat(String label, String value, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}
