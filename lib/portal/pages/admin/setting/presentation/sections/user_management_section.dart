import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/providers/settings_provider.dart';
import 'package:maya_flutter/portal/pages/admin/setting/presentation/widgets/settings_card.dart';

class UserManagementSection extends ConsumerWidget {
  const UserManagementSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);
    final users = state.managedUsers;
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);

    Color getRoleColor(String role) {
      switch (role.toLowerCase()) {
        case 'admin':
          return const Color(0xFF803B83);
        case 'teacher':
          return const Color(0xFFDB8750);
        case 'parent':
          return const Color(0xFF3B82F6);
        default:
          return Colors.grey;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsCard(
          title: 'User Management',
          subtitle: 'Manage platform users, roles, and access status.',
          padding: EdgeInsets.zero,
          trailing: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.person_add_outlined, size: 16),
            label: const Text('Invite User'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDB8750),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
          child: Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                color: theme.dividerColor.withValues(alpha: 0.05),
                child: Row(
                  children: [
                    const Expanded(
                        flex: 3,
                        child: Text('USER',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey))),
                    const Expanded(
                        flex: 2,
                        child: Text('ROLE',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey))),
                    const Expanded(
                        flex: 2,
                        child: Text('STATUS',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey))),
                    const Expanded(
                        flex: 2,
                        child: Text('LAST LOGIN',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey))),
                    SizedBox(width: 40, child: Container()),
                  ],
                ),
              ),
              ...users.map((user) {
                final roleColor = getRoleColor(user.role);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor:
                                      roleColor.withValues(alpha: 0.15),
                                  child: Text(user.name[0],
                                      style: TextStyle(
                                          color: roleColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(user.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13)),
                                      Text(user.email,
                                          style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: roleColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: roleColor.withValues(alpha: 0.2)),
                                ),
                                child: Text(user.role.toUpperCase(),
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: roleColor)),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: user.isActive
                                      ? Colors.green.withValues(alpha: 0.1)
                                      : Colors.red.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: user.isActive
                                                ? Colors.green
                                                : Colors.red)),
                                    const SizedBox(width: 6),
                                    Text(user.isActive ? 'Active' : 'Inactive',
                                        style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: user.isActive
                                                ? Colors.green
                                                : Colors.red)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(user.lastLogin,
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey)),
                          ),
                          SizedBox(
                            width: 40,
                            child: PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert, size: 20),
                              onSelected: (val) {
                                if (val == 'toggle') {
                                  notifier.toggleUserActive(user.id);
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                    value: 'edit', child: Text('Edit User')),
                                const PopupMenuItem(
                                    value: 'role', child: Text('Change Role')),
                                PopupMenuItem(
                                  value: 'toggle',
                                  child: Text(
                                      user.isActive
                                          ? 'Deactivate User'
                                          : 'Activate User',
                                      style: TextStyle(
                                          color: user.isActive
                                              ? Colors.red
                                              : Colors.green)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (user != users.last) const SettingsDivider(),
                  ],
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
