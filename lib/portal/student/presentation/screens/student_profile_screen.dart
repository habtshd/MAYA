import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/student/data/models/student_profile_model.dart';
import 'package:maya_flutter/portal/student/presentation/providers/student_profile_provider.dart';

class MyProfileScreen extends ConsumerWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profileState = ref.watch(studentProfileProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: theme.cardColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Request Update',
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: profileState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(color: theme.colorScheme.error))),
        data: (profile) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column: ID Card and Quick Info
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      _buildDigitalIdCard(theme, profile),
                      const SizedBox(height: 24),
                      _buildQuickInfoCard(theme, profile),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                // Right Column: Detailed Info Tabs
                Expanded(
                  flex: 2,
                  child: _buildDetailedInfoTabs(context, theme, profile),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDigitalIdCard(ThemeData theme, StudentProfileModel profile) {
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
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF2C3E50),
              borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.school, color: Colors.white.withValues(alpha: 0.9)),
                const SizedBox(width: 8),
                Text(
                  'MAYA INTERNATIONAL SCHOOL',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFDB8750), width: 3),
                    image: DecorationImage(
                      image: NetworkImage(profile.avatarUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${profile.firstName} ${profile.lastName}',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.titleLarge?.color,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Student',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFFDB8750),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
                // Barcode / ID placeholder
                Container(
                  height: 60,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.qr_code_2, size: 32, color: theme.textTheme.bodyLarge?.color),
                        Text(
                          profile.studentId,
                          style: TextStyle(
                            fontSize: 12,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                            color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickInfoCard(ThemeData theme, StudentProfileModel profile) {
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
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Academic Info',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: theme.textTheme.titleLarge?.color,
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(theme, Icons.grade, 'Grade', profile.grade),
          _buildInfoRow(theme, Icons.class_outlined, 'Section', profile.section),
        ],
      ),
    );
  }

  Widget _buildDetailedInfoTabs(BuildContext context, ThemeData theme, StudentProfileModel profile) {
    return DefaultTabController(
      length: 3,
      child: Container(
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
        child: Column(
          children: [
            TabBar(
              labelColor: const Color(0xFFDB8750),
              unselectedLabelColor: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
              indicatorColor: const Color(0xFFDB8750),
              tabs: const [
                Tab(text: 'Personal'),
                Tab(text: 'Medical'),
                Tab(text: 'Emergency'),
              ],
            ),
            SizedBox(
              height: 400, // Fixed height for tabs content for now
              child: TabBarView(
                children: [
                  _buildPersonalTab(theme, profile),
                  _buildMedicalTab(theme, profile),
                  _buildEmergencyTab(theme, profile),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalTab(ThemeData theme, StudentProfileModel profile) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildDetailField(theme, 'Full Name', '${profile.firstName} ${profile.lastName}'),
          const Divider(),
          _buildDetailField(theme, 'Date of Birth', profile.dateOfBirth),
          const Divider(),
          _buildDetailField(theme, 'Email Address', profile.email),
          const Divider(),
          _buildDetailField(theme, 'Phone Number', profile.phone),
          const Divider(),
          _buildDetailField(theme, 'Home Address', profile.address),
        ],
      ),
    );
  }

  Widget _buildMedicalTab(ThemeData theme, StudentProfileModel profile) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildDetailField(theme, 'Blood Group', profile.bloodGroup),
          const Divider(),
          _buildDetailField(theme, 'Allergies', 'None recorded'),
          const Divider(),
          _buildDetailField(theme, 'Medical Conditions', 'None recorded'),
        ],
      ),
    );
  }

  Widget _buildEmergencyTab(ThemeData theme, StudentProfileModel profile) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildDetailField(theme, 'Primary Contact', profile.emergencyContactName),
          const Divider(),
          _buildDetailField(theme, 'Contact Phone', profile.emergencyContactPhone),
          const Divider(),
          _buildDetailField(theme, 'Secondary Contact', 'Not provided'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(ThemeData theme, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.5)),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 14,
              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: theme.textTheme.bodyLarge?.color,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailField(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15,
                color: theme.textTheme.bodyLarge?.color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
