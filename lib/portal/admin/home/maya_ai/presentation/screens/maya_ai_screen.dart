import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_history_model.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/widgets/ai_chat_panel.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/widgets/ai_conversation_list.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/widgets/ai_insights_panel.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/widgets/ai_tools_panel.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/widgets/ai_history_panel.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/widgets/ai_feedback_panel.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/widgets/ai_settings_panel.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/widgets/ai_status_panel.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/providers/maya_ai_chat_provider.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/presentation/providers/maya_ai_status_provider.dart';

enum MayaAiSection {
  chat,
  insights,
  tools,
  history,
  feedback,
  settings,
  status,
}

class MayaAiScreen extends ConsumerStatefulWidget {
  final String? initialSection;
  final String? initialConversationId;

  const MayaAiScreen({
    super.key,
    this.initialSection,
    this.initialConversationId,
  });

  @override
  ConsumerState<MayaAiScreen> createState() => _MayaAiScreenState();
}

class _MayaAiScreenState extends ConsumerState<MayaAiScreen> {
  late MayaAiSection _currentSection;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _currentSection = _parseSection(widget.initialSection);
  }

  MayaAiSection _parseSection(String? sectionStr) {
    if (sectionStr == null) return MayaAiSection.chat;
    switch (sectionStr.toLowerCase()) {
      case 'insights':
        return MayaAiSection.insights;
      case 'tools':
        return MayaAiSection.tools;
      case 'history':
        return MayaAiSection.history;
      case 'feedback':
        return MayaAiSection.feedback;
      case 'settings':
        return MayaAiSection.settings;
      case 'status':
        return MayaAiSection.status;
      default:
        return MayaAiSection.chat;
    }
  }

  void _selectSection(MayaAiSection section) {
    setState(() => _currentSection = section);
    if (!MediaQuery.of(context).size.width.isFinite || MediaQuery.of(context).size.width < 900) {
      if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
        Navigator.pop(context);
      }
    }
  }

  void _handleUsePromptInChat(String prompt) {
    setState(() => _currentSection = MayaAiSection.chat);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mayaAiChatProvider.notifier).sendMessage(prompt);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;
    final isTablet = width >= 600 && width < 900;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: isDesktop
          ? null
          : Drawer(
              width: 280,
              child: _buildNavigationSidebar(theme, isMobileDrawer: true),
            ),
      body: Row(
        children: [
          // Left Sidebar Navigation (Desktop only)
          if (isDesktop)
            Container(
              width: 250,
              decoration: BoxDecoration(
                color: theme.cardColor,
                border: Border(right: BorderSide(color: theme.dividerColor.withValues(alpha: 0.15))),
              ),
              child: _buildNavigationSidebar(theme),
            ),

          // Middle Panel: If Chat section is active & Desktop/Tablet, show conversation list
          if (_currentSection == MayaAiSection.chat && (isDesktop || isTablet))
            Container(
              width: 280,
              decoration: BoxDecoration(
                color: theme.cardColor,
                border: Border(right: BorderSide(color: theme.dividerColor.withValues(alpha: 0.15))),
              ),
              child: AiConversationList(
                onConversationSelected: () {
                  if (!isDesktop && !isTablet && (_scaffoldKey.currentState?.isDrawerOpen ?? false)) {
                    Navigator.pop(context);
                  }
                },
              ),
            ),

          // Main Center Workspace
          Expanded(
            child: Column(
              children: [
                // For Mobile or Tablet when not in desktop mode, provide top bar to toggle drawer
                if (!isDesktop)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      border: Border(bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.15))),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.menu),
                          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                          tooltip: 'Navigation Menu',
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: ClipOval(
                            child: Transform.translate(
                              offset: const Offset(0, 4.0),
                              child: Transform.scale(
                                scale: 2.8,
                                child: Image.asset(
                                  'assets/images/mayaai_logo.png',
                                  width: 18,
                                  height: 18,
                                  filterQuality: FilterQuality.high,
                                  isAntiAlias: true,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getSectionTitle(_currentSection),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: theme.textTheme.bodyLarge?.color,
                          ),
                        ),
                        const Spacer(),
                        if (_currentSection == MayaAiSection.chat && !isTablet)
                          IconButton(
                            icon: const Icon(Icons.forum_outlined, color: Color(0xFFDB8750)),
                            tooltip: 'Conversations',
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                builder: (ctx) => SizedBox(
                                  height: 500,
                                  child: AiConversationList(onConversationSelected: () => Navigator.pop(ctx)),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),

                // Active Section Body
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1000),
                      child: SizedBox(
                        width: double.infinity,
                        height: double.infinity,
                        child: _buildSectionContent(),
                      ),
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

  String _getSectionTitle(MayaAiSection section) {
    switch (section) {
      case MayaAiSection.chat:
        return 'MayaAI Chat';
      case MayaAiSection.insights:
        return 'AI Diagnostic Insights';
      case MayaAiSection.tools:
        return 'Assistant Workflows';
      case MayaAiSection.history:
        return 'Activity Audit Log';
      case MayaAiSection.feedback:
        return 'Intelligence Feedback';
      case MayaAiSection.settings:
        return 'AI Configuration';
      case MayaAiSection.status:
        return 'System Status';
    }
  }

  Widget _buildSectionContent() {
    switch (_currentSection) {
      case MayaAiSection.chat:
        return AiChatPanel(onOpenSidebar: () => _scaffoldKey.currentState?.openDrawer());
      case MayaAiSection.insights:
        return AiInsightsPanel(onExecuteInChat: _handleUsePromptInChat);
      case MayaAiSection.tools:
        return AiToolsPanel(onUseResultInChat: _handleUsePromptInChat);
      case MayaAiSection.history:
        return const AiHistoryPanel();
      case MayaAiSection.feedback:
        return const AiFeedbackPanel();
      case MayaAiSection.settings:
        return const AiSettingsPanel();
      case MayaAiSection.status:
        return const AiStatusPanel();
    }
  }

  Widget _buildNavigationSidebar(ThemeData theme, {bool isMobileDrawer = false}) {
    final statusState = ref.watch(mayaAiStatusProvider);
    final isOnline = statusState.status?.engineStatus.type == AiEngineStatusType.connected;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sidebar Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Transform.translate(
                      offset: const Offset(0, 5.0),
                      child: Transform.scale(
                        scale: 2.8,
                        child: Image.asset(
                          'assets/images/mayaai_logo.png',
                          width: 28,
                          height: 28,
                          filterQuality: FilterQuality.high,
                          isAntiAlias: true,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MayaAI',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isOnline ? Colors.green : Colors.orange,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isOnline ? 'Active Conduit' : 'Fallback Cache',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isOnline ? Colors.green : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Section Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              children: [
                _buildNavItem(
                  icon: Icons.chat_bubble_outline,
                  activeIcon: Icons.chat_bubble,
                  title: 'MayaAI Chat',
                  section: MayaAiSection.chat,
                  theme: theme,
                ),
                _buildNavItem(
                  icon: Icons.insights_outlined,
                  activeIcon: Icons.insights,
                  title: 'AI Insights',
                  section: MayaAiSection.insights,
                  theme: theme,
                  badgeText: 'Live',
                  badgeColor: const Color(0xFFDB8750),
                ),
                _buildNavItem(
                  icon: Icons.handyman_outlined,
                  activeIcon: Icons.handyman,
                  title: 'Assistant Workflows',
                  section: MayaAiSection.tools,
                  theme: theme,
                ),
                _buildNavItem(
                  icon: Icons.history_outlined,
                  activeIcon: Icons.history,
                  title: 'Activity Audit Log',
                  section: MayaAiSection.history,
                  theme: theme,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1),
                ),
                _buildNavItem(
                  icon: Icons.thumb_up_alt_outlined,
                  activeIcon: Icons.thumb_up_alt,
                  title: 'Feedback Portal',
                  section: MayaAiSection.feedback,
                  theme: theme,
                ),
                _buildNavItem(
                  icon: Icons.tune_outlined,
                  activeIcon: Icons.tune,
                  title: 'AI Configuration',
                  section: MayaAiSection.settings,
                  theme: theme,
                ),
                _buildNavItem(
                  icon: Icons.monitor_heart_outlined,
                  activeIcon: Icons.monitor_heart,
                  title: 'System Status',
                  section: MayaAiSection.status,
                  theme: theme,
                  badgeText: isOnline ? 'OK' : 'Check',
                  badgeColor: isOnline ? Colors.green : Colors.red,
                ),
              ],
            ),
          ),

          // Bottom Info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.dividerColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, size: 18, color: Color(0xFF3B82F6)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Strict Educational RBAC Enforced · Zero External PII Retention',
                      style: TextStyle(fontSize: 10, color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String title,
    required MayaAiSection section,
    required ThemeData theme,
    String? badgeText,
    Color? badgeColor,
  }) {
    final isSelected = _currentSection == section;
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFDB8750).withValues(alpha: 0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: Icon(
          isSelected ? activeIcon : icon,
          size: 20,
          color: isSelected ? const Color(0xFFDB8750) : theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? const Color(0xFFDB8750) : theme.textTheme.bodyMedium?.color,
          ),
        ),
        trailing: badgeText != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: (badgeColor ?? const Color(0xFF3B82F6)).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badgeColor ?? const Color(0xFF3B82F6),
                  ),
                ),
              )
            : null,
        onTap: () => _selectSection(section),
      ),
    );
  }
}
