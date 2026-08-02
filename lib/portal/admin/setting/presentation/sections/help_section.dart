import 'package:flutter/material.dart';
import 'package:maya_flutter/portal/admin/setting/presentation/widgets/settings_card.dart';

class HelpSection extends StatelessWidget {
  const HelpSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsCard(
          title: 'Help & Support',
          subtitle: 'Get assistance and view documentation.',
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8)),
                    child:
                        const Icon(Icons.menu_book, color: Color(0xFF3B82F6))),
                title: const Text('Documentation',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Read guides and tutorials.'),
                trailing: const Icon(Icons.open_in_new, size: 16),
                onTap: () {},
              ),
              const SettingsDivider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.support_agent,
                        color: Color(0xFF10B981))),
                title: const Text('Contact Support',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle:
                    const Text('Open a ticket with the Maya support team.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              const SettingsDivider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.bug_report_outlined,
                        color: Color(0xFFEF4444))),
                title: const Text('Report a Problem',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle:
                    const Text('Let us know if something isn\'t working.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SettingsCard(
          title: 'About',
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2))
                        ]),
                    child: ClipOval(
                      child: Image.asset('assets/images/logo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.school,
                              color: theme.primaryColor,
                              size: 24)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Maya Education Management System',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14)),
                      Text('Version 1.0.0 (Build 42)',
                          style: TextStyle(
                              fontSize: 12,
                              color: theme.textTheme.bodySmall?.color
                                  ?.withValues(alpha: 0.7))),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const SettingsDivider(),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Powered by ',
                      style: TextStyle(
                          fontSize: 12,
                          color: theme.textTheme.bodySmall?.color
                              ?.withValues(alpha: 0.6))),
                  const Text('Brake.net',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFDB8750))),
                ],
              ),
              const SizedBox(height: 8),
              Text('© 2026 Maya Education. All rights reserved.',
                  style: TextStyle(
                      fontSize: 11,
                      color: theme.textTheme.bodySmall?.color
                          ?.withValues(alpha: 0.5))),
            ],
          ),
        ),
      ],
    );
  }
}
