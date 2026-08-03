import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/repositories/maya_ai_repository.dart';

class AiFeedbackPanel extends ConsumerStatefulWidget {
  const AiFeedbackPanel({super.key});

  @override
  ConsumerState<AiFeedbackPanel> createState() => _AiFeedbackPanelState();
}

class _AiFeedbackPanelState extends ConsumerState<AiFeedbackPanel> {
  int _selectedRating = 1; // 1 = helpful, -1 = not helpful
  final TextEditingController _feedbackController = TextEditingController();
  bool _reportInaccurate = false;
  bool _isSubmitting = false;
  bool _submitted = false;

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _submitGeneralFeedback() async {
    setState(() => _isSubmitting = true);
    try {
      final repo = ref.read(mayaAiRepositoryProvider);
      await repo.submitFeedback(
        messageId: 'general_portal_feedback_${DateTime.now().millisecondsSinceEpoch}',
        rating: _selectedRating,
        feedbackText: _feedbackController.text.trim(),
        reportInaccurate: _reportInaccurate,
      );
      setState(() {
        _isSubmitting = false;
        _submitted = true;
      });
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error submitting feedback: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.dividerColor.withValues(alpha: 0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.thumb_up_alt_outlined, color: Color(0xFF3B82F6), size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('MayaAI Intelligence Feedback Portal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.textTheme.bodyLarge?.color)),
                              Text('Help our data science team refine AI models for educational management accuracy.', style: TextStyle(fontSize: 12, color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.8))),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 36),

                    if (_submitted) ...[
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: Column(
                            children: [
                              const Icon(Icons.check_circle, color: Colors.green, size: 56),
                              const SizedBox(height: 16),
                              const Text('Thank You for Your Feedback!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              const Text('Your input has been stored in our continuous alignment database.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Colors.grey)),
                              const SizedBox(height: 24),
                              OutlinedButton(
                                onPressed: () => setState(() {
                                  _submitted = false;
                                  _feedbackController.clear();
                                  _reportInaccurate = false;
                                }),
                                child: const Text('Submit Another Review'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else ...[
                      const Text('Overall MayaAI Experience & Accuracy:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() => _selectedRating = 1),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                decoration: BoxDecoration(
                                  color: _selectedRating == 1 ? const Color(0xFF3B82F6).withValues(alpha: 0.15) : theme.scaffoldBackgroundColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: _selectedRating == 1 ? const Color(0xFF3B82F6) : theme.dividerColor.withValues(alpha: 0.2), width: _selectedRating == 1 ? 2 : 1),
                                ),
                                child: Column(
                                  children: [
                                    Icon(Icons.thumb_up, color: _selectedRating == 1 ? const Color(0xFF3B82F6) : Colors.grey, size: 28),
                                    const SizedBox(height: 8),
                                    Text('Helpful & Accurate', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _selectedRating == 1 ? const Color(0xFF3B82F6) : theme.textTheme.bodyMedium?.color)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() => _selectedRating = -1),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                decoration: BoxDecoration(
                                  color: _selectedRating == -1 ? Colors.red.withValues(alpha: 0.15) : theme.scaffoldBackgroundColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: _selectedRating == -1 ? Colors.red : theme.dividerColor.withValues(alpha: 0.2), width: _selectedRating == -1 ? 2 : 1),
                                ),
                                child: Column(
                                  children: [
                                    Icon(Icons.thumb_down, color: _selectedRating == -1 ? Colors.red : Colors.grey, size: 28),
                                    const SizedBox(height: 8),
                                    Text('Needs Improvement', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _selectedRating == -1 ? Colors.red : theme.textTheme.bodyMedium?.color)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      const Text('Detailed Observations or Comments:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _feedbackController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Share any specific responses that were exceptionally useful or required correction...',
                          hintStyle: const TextStyle(fontSize: 13),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.all(16),
                        ),
                      ),
                      const SizedBox(height: 16),

                      CheckboxListTile(
                        value: _reportInaccurate,
                        onChanged: (val) => setState(() => _reportInaccurate = val ?? false),
                        title: const Text('Report factual inaccuracy or hallucination in recent school data outputs', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Flagged issues undergo high-priority verification against database schemas.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        activeColor: Colors.red,
                      ),
                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: _isSubmitting
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.send, size: 18),
                          label: Text(_isSubmitting ? 'Submitting...' : 'Submit AI Feedback', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDB8750),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _isSubmitting ? null : _submitGeneralFeedback,
                        ),
                      ),
                    ],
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
