import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/service/communication/presentation/widgets/conversation_list_panel.dart';
import 'package:maya_flutter/portal/admin/service/communication/presentation/widgets/chat_panel.dart';
import 'package:maya_flutter/portal/admin/service/communication/presentation/widgets/conversation_details_panel.dart';

class CommunicationsScreen extends ConsumerWidget {
  const CommunicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 768;
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Row(
        children: [
          // Left Panel: Always visible (except if we wanted to hide it on mobile when a chat is open, but we use a separate screen for that via GoRouter)
          ConversationListPanel(isMobile: isMobile),
          
          if (!isMobile) ...[
            // Center Panel: Chat
            const Expanded(
              child: ChatPanel(isMobile: false),
            ),
            
            // Right Panel: Details (Only on Desktop)
            if (isDesktop)
              const ConversationDetailsPanel(),
          ],
        ],
      ),
    );
  }
}
