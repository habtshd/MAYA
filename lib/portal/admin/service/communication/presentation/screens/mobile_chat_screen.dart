import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/service/communication/presentation/widgets/chat_panel.dart';

class MobileChatScreen extends ConsumerWidget {
  final String conversationId;
  const MobileChatScreen({super.key, required this.conversationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The provider state should already have the conversationId set when they tapped the list item,
    // but just in case, we rely on the ChatPanel reading it from state.
    // In a real app we might set it here if this screen was accessed via a deep link.
    return const Scaffold(
      body: SafeArea(
        child: ChatPanel(isMobile: true),
      ),
    );
  }
}
