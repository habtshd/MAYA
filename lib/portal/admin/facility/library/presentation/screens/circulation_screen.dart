import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/facility/library/presentation/providers/circulation_provider.dart';

class CirculationScreen extends ConsumerStatefulWidget {
  const CirculationScreen({super.key});

  @override
  ConsumerState<CirculationScreen> createState() => _CirculationScreenState();
}

class _CirculationScreenState extends ConsumerState<CirculationScreen> {
  final _copyIdController = TextEditingController();
  final _memberIdController = TextEditingController();

  bool _isCheckoutMode = true;

  @override
  void dispose() {
    _copyIdController.dispose();
    _memberIdController.dispose();
    super.dispose();
  }

  void _processAction() {
    final copyId = _copyIdController.text.trim();
    if (copyId.isEmpty) return;

    if (_isCheckoutMode) {
      final memberId = _memberIdController.text.trim();
      if (memberId.isEmpty) return;
      ref.read(circulationProvider.notifier).checkoutCopy(copyId, memberId);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Checkout successful')));
    } else {
      ref.read(circulationProvider.notifier).returnCopy(copyId);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Return successful')));
    }

    _copyIdController.clear();
    _memberIdController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Circulation Desk'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('Check Out'),
                    selected: _isCheckoutMode,
                    onSelected: (val) => setState(() => _isCheckoutMode = true),
                    selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                  ),
                  const SizedBox(width: 16),
                  ChoiceChip(
                    label: const Text('Return'),
                    selected: !_isCheckoutMode,
                    onSelected: (val) =>
                        setState(() => _isCheckoutMode = false),
                    selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _copyIdController,
                decoration: const InputDecoration(
                  labelText: 'Scan Book Barcode (Copy ID)',
                  prefixIcon: Icon(Icons.qr_code_scanner),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              if (_isCheckoutMode)
                TextField(
                  controller: _memberIdController,
                  decoration: const InputDecoration(
                    labelText: 'Scan Member ID',
                    prefixIcon: Icon(Icons.badge),
                    border: OutlineInputBorder(),
                  ),
                ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _processAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  _isCheckoutMode ? 'Process Checkout' : 'Process Return',
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
