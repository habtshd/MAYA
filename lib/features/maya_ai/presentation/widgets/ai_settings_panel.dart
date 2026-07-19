import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AiSettingsPanel extends ConsumerStatefulWidget {
  const AiSettingsPanel({super.key});

  @override
  ConsumerState<AiSettingsPanel> createState() => _AiSettingsPanelState();
}

class _AiSettingsPanelState extends ConsumerState<AiSettingsPanel> {
  String _selectedModel = 'MayaEngine-v4 (EduTuned Claude 3.5 Sonnet)';
  String _responseStyle = 'Concise & Targeted';
  bool _enableRealTimeSync = true;
  bool _enableProactiveInsights = true;
  bool _enableDataAnonymization = true;
  String _retentionPeriod = '90 Days';

  void _saveSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('MayaAI settings successfully updated'),
          backgroundColor: Color(0xFFDB8750)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: theme.dividerColor.withValues(alpha: 0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF3B82F6).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.tune,
                              color: Color(0xFF3B82F6), size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('MayaAI Configuration & Preferences',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: theme.textTheme.bodyLarge?.color)),
                              Text(
                                  'Manage AI behavior, response depth, model parameters, and privacy controls.',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: theme.textTheme.bodySmall?.color
                                          ?.withValues(alpha: 0.8))),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 36),

                    // Model Configuration
                    const Text('AI Engine & Model Selection',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedModel,
                      items: [
                        'MayaEngine-v4 (EduTuned Claude 3.5 Sonnet)',
                        'MayaEngine-Fast (EduTuned Claude 3.5 Haiku)',
                        'GPT-4o Enterprise School Connector',
                        'Gemini 1.5 Pro Long-Context Analytics',
                      ]
                          .map((m) => DropdownMenuItem(
                              value: m,
                              child: Text(m,
                                  style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedModel = val!),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Response Preferences
                    const Text('Default Response Depth & Style',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        'Concise & Targeted',
                        'Comprehensive Explanation',
                        'Executive Bullet Points',
                        'Data & KPI Focus',
                      ].map((style) {
                        final isSelected = _responseStyle == style;
                        return ChoiceChip(
                          label: Text(style,
                              style: TextStyle(
                                  fontSize: 13,
                                  color: isSelected
                                      ? Colors.white
                                      : theme.textTheme.bodyMedium?.color)),
                          selected: isSelected,
                          selectedColor: const Color(0xFFDB8750),
                          backgroundColor: theme.scaffoldBackgroundColor,
                          onSelected: (_) =>
                              setState(() => _responseStyle = style),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Feature Availability
                    const Text('AI Features & Automation',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      title: const Text('Real-Time Database Context Sync',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text(
                          'Allow MayaAI to live-query student grades, attendance, and finance records during chat.',
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                      value: _enableRealTimeSync,
                      onChanged: (val) =>
                          setState(() => _enableRealTimeSync = val),
                      activeThumbColor: const Color(0xFFDB8750),
                    ),
                    SwitchListTile(
                      title: const Text('Proactive Anomaly Alerts & Insights',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text(
                          'Automatically generate diagnostic risk cards on the command center and insights tabs.',
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                      value: _enableProactiveInsights,
                      onChanged: (val) =>
                          setState(() => _enableProactiveInsights = val),
                      activeThumbColor: const Color(0xFFDB8750),
                    ),
                    SwitchListTile(
                      title: const Text('Strict PII & Student Privacy Masking',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text(
                          'Anonymize sensitive safeguarding notes before processing in external LLM conduits.',
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                      value: _enableDataAnonymization,
                      onChanged: (val) =>
                          setState(() => _enableDataAnonymization = val),
                      activeThumbColor: const Color(0xFFDB8750),
                    ),
                    const SizedBox(height: 24),

                    // Retention
                    const Text('Conversation Retention & Audit Log',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _retentionPeriod,
                      items: [
                        '30 Days',
                        '90 Days',
                        '1 Academic Year',
                        'Permanent (Indefinite)'
                      ]
                          .map((r) => DropdownMenuItem(
                              value: r,
                              child: Text(r,
                                  style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (val) =>
                          setState(() => _retentionPeriod = val!),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save, size: 18),
                        label: const Text('Save Configuration',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDB8750),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _saveSettings,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
