import 'package:flutter/material.dart';
import '../../data/repositories/settings_repository.dart';
import '../widgets/settings_card.dart';

class SecuritySection extends StatefulWidget {
  const SecuritySection({super.key});

  @override
  State<SecuritySection> createState() => _SecuritySectionState();
}

class _SecuritySectionState extends State<SecuritySection> {
  bool _mfaEnabled = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final repo = SettingsRepository(null
        as dynamic); // using mock data so we don't need real prefs here for UI display
    final sessions = [
      {
        'device': 'Chrome — Windows',
        'location': 'Dubai, UAE',
        'ip': '192.168.1.1',
        'lastActive': 'Now (current session)',
        'isCurrent': 'true',
      },
      {
        'device': 'Safari — iPhone 15',
        'location': 'Dubai, UAE',
        'ip': '192.168.1.55',
        'lastActive': '2 hours ago',
        'isCurrent': 'false',
      },
      {
        'device': 'Chrome — MacBook Pro',
        'location': 'Abu Dhabi, UAE',
        'ip': '10.0.0.12',
        'lastActive': 'Yesterday',
        'isCurrent': 'false',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsCard(
          title: 'Account Security',
          subtitle:
              'Manage your security preferences and two-factor authentication.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.shield_outlined,
                        color: Colors.green, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Your account is secure.',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: theme.textTheme.bodyLarge?.color)),
                        const SizedBox(height: 2),
                        Text('No security issues found.',
                            style: TextStyle(
                                fontSize: 12,
                                color: theme.textTheme.bodySmall?.color
                                    ?.withValues(alpha: 0.7))),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const SettingsDivider(),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Two-Factor Authentication (2FA)',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: theme.textTheme.bodyLarge?.color)),
                        const SizedBox(height: 4),
                        Text(
                            'Add an extra layer of security to your account using an authenticator app.',
                            style: TextStyle(
                                fontSize: 12,
                                color: theme.textTheme.bodySmall?.color
                                    ?.withValues(alpha: 0.7))),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Switch.adaptive(
                    value: _mfaEnabled,
                    onChanged: (val) {
                      setState(() => _mfaEnabled = val);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                Text(val ? '2FA enabled.' : '2FA disabled.')),
                      );
                    },
                    activeColor: const Color(0xFFDB8750),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SettingsCard(
          title: 'Active Sessions',
          subtitle: 'Manage devices currently logged into your account.',
          padding: EdgeInsets.zero,
          trailing: TextButton(
            onPressed: () {
              // Sign out all other sessions dialog
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sign out all other sessions',
                style: TextStyle(fontSize: 12)),
          ),
          child: Column(
            children: sessions.map((s) {
              final isCurrent = s['isCurrent'] == 'true';
              return Column(
                children: [
                  ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    leading: Icon(
                      s['device']!.contains('iPhone')
                          ? Icons.phone_iphone
                          : Icons.laptop_mac,
                      size: 28,
                      color: isCurrent ? const Color(0xFFDB8750) : Colors.grey,
                    ),
                    title: Row(
                      children: [
                        Text(s['device']!,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14)),
                        if (isCurrent) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDB8750)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('CURRENT',
                                style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFDB8750))),
                          ),
                        ],
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${s['location']} • ${s['ip']}',
                              style: const TextStyle(fontSize: 12)),
                          const SizedBox(height: 2),
                          Text('Last active: ${s['lastActive']}',
                              style: TextStyle(
                                  fontSize: 11,
                                  color:
                                      isCurrent ? Colors.green : Colors.grey)),
                        ],
                      ),
                    ),
                    trailing: isCurrent
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.logout,
                                size: 20, color: Colors.grey),
                            tooltip: 'Sign out this device',
                            onPressed: () {},
                          ),
                  ),
                  if (s != sessions.last) const SettingsDivider(),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
