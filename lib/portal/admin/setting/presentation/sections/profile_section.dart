import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/shared/widgets/maya_button.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/providers/settings_provider.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/widgets/settings_card.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/widgets/settings_form_field.dart';

class ProfileSection extends ConsumerStatefulWidget {
  final String role;
  final String email;

  const ProfileSection({super.key, required this.role, required this.email});

  @override
  ConsumerState<ProfileSection> createState() => _ProfileSectionState();
}

class _ProfileSectionState extends ConsumerState<ProfileSection> {
  final _nameController = TextEditingController(text: 'Admin User');
  final _phoneController = TextEditingController(text: '+1 (555) 123-4567');
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    // In a real app, this would call a backend endpoint.
    // For now, we simulate success via the provider.
    ref
        .read(settingsProvider.notifier)
        .clearMessages(); // clear existing messages
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully.')),
    );
  }

  void _changePassword() {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Passwords do not match.',
                style: TextStyle(color: Colors.red))),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password changed successfully.')),
    );
    _passwordController.clear();
    _confirmPasswordController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(settingsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsCard(
          title: 'Personal Information',
          subtitle: 'Update your photo and personal details.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDB8750),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFDB8750).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text('A',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.upload_outlined, size: 16),
                        label: const Text('Change Photo'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.scaffoldBackgroundColor,
                          foregroundColor: theme.textTheme.bodyLarge?.color,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                                color:
                                    theme.dividerColor.withValues(alpha: 0.2)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('JPG, GIF or PNG. Max size 2MB',
                          style: TextStyle(
                              fontSize: 11,
                              color: theme.textTheme.bodySmall?.color
                                  ?.withValues(alpha: 0.7))),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SettingsInfoRow(
                  label: 'Email address',
                  value: widget.email,
                  icon: Icons.email_outlined),
              SettingsInfoRow(
                label: 'Role',
                value: widget.role.toUpperCase(),
                icon: Icons.badge_outlined,
                valueWidget: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF803B83).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.role.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF803B83)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const SettingsDivider(),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                      child: SettingsFormField(
                          label: 'Full Name', controller: _nameController)),
                  const SizedBox(width: 16),
                  Expanded(
                      child: SettingsFormField(
                          label: 'Phone Number', controller: _phoneController)),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  MayaButton(
                      label: 'Save Changes',
                      onPressed: _saveProfile,
                      isLoading: state.isSaving),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SettingsCard(
          title: 'Change Password',
          subtitle: 'Update your account password.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsFormField(
                  label: 'New Password',
                  controller: _passwordController,
                  obscureText: true),
              const SizedBox(height: 16),
              SettingsFormField(
                  label: 'Confirm Password',
                  controller: _confirmPasswordController,
                  obscureText: true),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  MayaButton(
                      label: 'Update Password', onPressed: _changePassword),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
