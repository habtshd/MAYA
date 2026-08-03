import 'package:flutter/material.dart';

class StudentHostelScreen extends StatelessWidget {
  const StudentHostelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Hostel'),
        backgroundColor: theme.cardColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildRoomCard(theme),
            const SizedBox(height: 24),
            _buildRoommatesCard(theme),
            const SizedBox(height: 24),
            _buildMaintenanceCard(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomCard(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(Icons.meeting_room, size: 64, color: const Color(0xFFDB8750).withValues(alpha: 0.8)),
          const SizedBox(height: 16),
          Text(
            'Room 402',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: theme.textTheme.titleLarge?.color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Building B - West Wing',
            style: TextStyle(
              fontSize: 16,
              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildRoomStat(theme, Icons.bed, 'Bed', 'B2'),
              _buildRoomStat(theme, Icons.wifi, 'Wi-Fi', 'Active'),
              _buildRoomStat(theme, Icons.cleaning_services, 'Cleaning', 'Thursdays'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoomStat(ThemeData theme, IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFDB8750)),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: theme.textTheme.titleLarge?.color,
          ),
        ),
      ],
    );
  }

  Widget _buildRoommatesCard(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Roommates',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: theme.textTheme.titleLarge?.color,
            ),
          ),
          const SizedBox(height: 16),
          _buildRoommateItem(theme, 'James Smith', 'Bed B1'),
          const Divider(),
          _buildRoommateItem(theme, 'Michael Brown', 'Bed B3'),
        ],
      ),
    );
  }

  Widget _buildRoommateItem(ThemeData theme, String name, String bed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              shape: BoxShape.circle,
            ),
            child: const Center(child: Icon(Icons.person, color: Colors.grey)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(fontWeight: FontWeight.bold, color: theme.textTheme.bodyLarge?.color),
                ),
                Text(
                  bed,
                  style: TextStyle(fontSize: 12, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.message_outlined, size: 20),
            color: const Color(0xFFDB8750),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildMaintenanceCard(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFDB8750).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDB8750).withValues(alpha: 0.3)),
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          const Icon(Icons.build_circle, size: 40, color: Color(0xFFDB8750)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Need a Repair?',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFDB8750)),
                ),
                const SizedBox(height: 4),
                Text(
                  'Submit a maintenance request for your room.',
                  style: TextStyle(fontSize: 13, color: theme.textTheme.bodyMedium?.color),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDB8750),
              foregroundColor: Colors.white,
            ),
            child: const Text('Request'),
          ),
        ],
      ),
    );
  }
}
