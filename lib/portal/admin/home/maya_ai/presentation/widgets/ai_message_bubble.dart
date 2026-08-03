import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_conversation_model.dart';

class AiMessageBubble extends StatefulWidget {
  final AiMessage message;
  final VoidCallback? onRetry;
  final Function(int rating)? onFeedback;

  const AiMessageBubble({
    super.key,
    required this.message,
    this.onRetry,
    this.onFeedback,
  });

  @override
  State<AiMessageBubble> createState() => _AiMessageBubbleState();
}

class _AiMessageBubbleState extends State<AiMessageBubble> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _copyText() async {
    await Clipboard.setData(ClipboardData(text: widget.message.content));
    setState(() => _copied = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = widget.message.role == AiMessageRole.user;
    final isSystem = widget.message.role == AiMessageRole.system;
    final isFailed = widget.message.status == AiMessageStatus.failed;
    final isSending = widget.message.status == AiMessageStatus.sending;

    if (isSystem) {
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: theme.dividerColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            widget.message.content,
            style: TextStyle(fontSize: 12, color: theme.textTheme.bodySmall?.color),
          ),
        ),
      );
    }

    final isDark = theme.brightness == Brightness.dark;
    final aiBubbleColor = isDark ? const Color(0xFF1E2430) : const Color(0xFFF0F5FF);
    final userBubbleColor = isDark ? const Color(0xFF382A1D) : const Color(0xFFF0E6D2);
    final borderColor = isDark ? const Color(0xFF3B82F6).withValues(alpha: 0.3) : const Color(0xFF3B82F6).withValues(alpha: 0.2);

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser) ...[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.4)),
                ),
                child: ClipOval(
                  child: Transform.translate(
                    offset: const Offset(0, 4.0),
                    child: Transform.scale(
                      scale: 2.8,
                      child: Image.asset(
                        'assets/images/mayaai_logo.png',
                        width: 20,
                        height: 20,
                        filterQuality: FilterQuality.high,
                        isAntiAlias: true,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Flexible(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 720),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isUser ? userBubbleColor : aiBubbleColor,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isUser ? 16 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 16),
                  ),
                  border: isUser ? null : Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isUser) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'MayaAI Assistant',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3B82F6),
                            ),
                          ),
                          Text(
                            DateFormat.jm().format(widget.message.timestamp),
                            style: TextStyle(
                              fontSize: 10,
                              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    SelectableText(
                      widget.message.content,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (isUser)
                          Text(
                            DateFormat.jm().format(widget.message.timestamp),
                            style: TextStyle(
                              fontSize: 10,
                              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                            ),
                          ),
                        if (isSending)
                          const Row(
                            children: [
                              SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 6),
                              Text('Sending...', style: TextStyle(fontSize: 11, color: Colors.grey)),
                            ],
                          ),
                        if (isFailed)
                          Row(
                            children: [
                              const Icon(Icons.error_outline, color: Colors.red, size: 14),
                              const SizedBox(width: 4),
                              const Text('Failed to send', style: TextStyle(fontSize: 11, color: Colors.red)),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: widget.onRetry,
                                child: const Text(
                                  'Retry',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFFDB8750),
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        if (!isUser && !isFailed)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Copy
                              IconButton(
                                icon: Icon(
                                  _copied ? Icons.check : Icons.copy_outlined,
                                  size: 14,
                                  color: _copied ? Colors.green : Colors.grey,
                                ),
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                tooltip: _copied ? 'Copied' : 'Copy response',
                                onPressed: _copyText,
                              ),
                              const SizedBox(width: 8),
                              // Thumbs Up
                              IconButton(
                                icon: Icon(
                                  widget.message.feedbackRating == 1
                                      ? Icons.thumb_up
                                      : Icons.thumb_up_outlined,
                                  size: 14,
                                  color: widget.message.feedbackRating == 1
                                      ? const Color(0xFFDB8750)
                                      : Colors.grey,
                                ),
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                tooltip: 'Helpful',
                                onPressed: () => widget.onFeedback?.call(1),
                              ),
                              const SizedBox(width: 4),
                              // Thumbs Down
                              IconButton(
                                icon: Icon(
                                  widget.message.feedbackRating == -1
                                      ? Icons.thumb_down
                                      : Icons.thumb_down_outlined,
                                  size: 14,
                                  color: widget.message.feedbackRating == -1
                                      ? Colors.red
                                      : Colors.grey,
                                ),
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.all(4),
                                tooltip: 'Not helpful',
                                onPressed: () => widget.onFeedback?.call(-1),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (isUser) ...[
              const SizedBox(width: 12),
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFFDB8750),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(Icons.person, color: Colors.white, size: 18),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
