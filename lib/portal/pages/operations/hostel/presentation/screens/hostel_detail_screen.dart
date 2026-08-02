import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/pages/operations/hostel/data/models/hostel_model.dart';
import 'package:maya_flutter/portal/pages/operations/hostel/presentation/providers/hostel_provider.dart';

class HostelDetailScreen extends ConsumerWidget {
  final String hostelId;

  const HostelDetailScreen({super.key, required this.hostelId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final hostelsAsync = ref.watch(hostelsProvider);
    final roomsAsync = ref.watch(roomsProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Hostel Details'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: hostelsAsync.when(
        data: (hostels) {
          final hostel = hostels.firstWhere((h) => h.id == hostelId,
              orElse: () => HostelModel(
                  id: '',
                  name: 'Not Found',
                  capacity: 0,
                  wardenId: '',
                  wardenName: '',
                  gender: ''));

          if (hostel.id.isEmpty) {
            return const Center(child: Text('Hostel not found'));
          }

          return roomsAsync.when(
            data: (rooms) {
              final hostelRooms =
                  rooms.where((r) => r.hostelId == hostelId).toList();
              final totalOccupants = hostelRooms.fold<int>(
                  0, (sum, room) => sum + room.currentOccupants.length);

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: ListView(
                    padding: const EdgeInsets.all(24.0),
                    children: [
                      // Header Card
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 40,
                                backgroundColor: hostel.gender == 'Girls'
                                    ? Colors.pink.shade100
                                    : hostel.gender == 'Boys'
                                        ? Colors.blue.shade100
                                        : Colors.purple.shade100,
                                child: Icon(
                                  Icons.apartment,
                                  size: 40,
                                  color: hostel.gender == 'Girls'
                                      ? Colors.pink
                                      : hostel.gender == 'Boys'
                                          ? Colors.blue
                                          : Colors.purple,
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      hostel.name,
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryColor,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text('Warden: ${hostel.wardenName}',
                                        style: const TextStyle(fontSize: 16)),
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        _buildInfoChip(
                                            'Gender: ${hostel.gender}'),
                                        const SizedBox(width: 12),
                                        _buildInfoChip(
                                            'Capacity: $totalOccupants / ${hostel.capacity}'),
                                        const SizedBox(width: 12),
                                        _buildInfoChip(
                                            'Rooms: ${hostelRooms.length}'),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () {
                                  // TODO: Add Room logic
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Add Room'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Rooms & Occupants',
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: hostelRooms.length,
                        itemBuilder: (context, index) {
                          final room = hostelRooms[index];
                          final isFull =
                              room.currentOccupants.length >= room.capacity;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ExpansionTile(
                              leading: Icon(Icons.meeting_room,
                                  color: isFull ? Colors.red : Colors.green),
                              title: Text('Room ${room.roomNumber}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              subtitle: Text(
                                  '${room.currentOccupants.length} / ${room.capacity} Beds Occupied'),
                              children: [
                                if (room.currentOccupants.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Text(
                                        'No occupants assigned to this room yet.',
                                        style: TextStyle(color: Colors.grey)),
                                  )
                                else
                                  ...room.currentOccupants.map((studentId) {
                                    return ListTile(
                                      leading: const CircleAvatar(
                                          child: Icon(Icons.person, size: 16)),
                                      title: Text(studentId),
                                      trailing: IconButton(
                                        icon: const Icon(
                                            Icons.remove_circle_outline,
                                            color: Colors.red),
                                        onPressed: () {
                                          ref
                                              .read(
                                                  hostelActionProvider.notifier)
                                              .removeStudentFromRoom(
                                                  room.id, studentId);
                                        },
                                      ),
                                    );
                                  }),
                                if (!isFull)
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: TextButton.icon(
                                      onPressed: () {
                                        // TODO: Show student picker dialog
                                      },
                                      icon: const Icon(Icons.person_add),
                                      label: const Text('Assign Student'),
                                    ),
                                  )
                              ],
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
        error: (e, st) => Center(child: Text('Error loading hostel: $e')),
      ),
    );
  }

  Widget _buildInfoChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
    );
  }
}
