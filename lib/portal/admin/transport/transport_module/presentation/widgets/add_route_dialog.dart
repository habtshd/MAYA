import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/transport/transport_module/presentation/providers/transport_provider.dart';
import 'package:maya_flutter/portal/admin/transport/transport_module/data/models/transport_model.dart';

class AddRouteDialog extends ConsumerStatefulWidget {
  const AddRouteDialog({super.key});

  @override
  ConsumerState<AddRouteDialog> createState() => _AddRouteDialogState();
}

class _AddRouteDialogState extends ConsumerState<AddRouteDialog> {
  final _formKey = GlobalKey<FormState>();

  String _routeName = '';
  String _busNumber = '';
  String _driverName = '';
  String _driverPhone = '';
  int _capacity = 40;

  bool _isSubmitting = false;
  String? _errorMsg;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Transport Route'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_errorMsg != null)
                  Container(
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.only(bottom: 16),
                    color: Colors.red.withValues(alpha: 0.1),
                    child: Text(_errorMsg!,
                        style: const TextStyle(color: Colors.red)),
                  ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Route Name'),
                  onChanged: (val) => _routeName = val,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Bus Number'),
                  onChanged: (val) => _busNumber = val,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Driver Name'),
                  onChanged: (val) => _driverName = val,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Driver Phone'),
                  onChanged: (val) => _driverPhone = val,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Capacity'),
                  keyboardType: TextInputType.number,
                  initialValue: _capacity.toString(),
                  onChanged: (val) => _capacity = int.tryParse(val) ?? 40,
                  validator: (val) => val == null || int.tryParse(val) == null
                      ? 'Must be a valid number'
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white),
          child: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Save'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMsg = null;
    });

    try {
      final route = TransportRoute(
        id: '',
        routeName: _routeName,
        busNumber: _busNumber,
        driverName: _driverName,
        driverPhone: _driverPhone,
        capacity: _capacity,
        studentIds: [],
        stops: ['Main Campus'],
      );

      final newRoute =
          await ref.read(transportProvider.notifier).addRoute(route);

      if (newRoute != null) {
        if (mounted) Navigator.of(context).pop();
      } else {
        setState(() {
          _errorMsg = ref.read(transportProvider).error ?? 'Unknown error';
          _isSubmitting = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMsg = e.toString();
        _isSubmitting = false;
      });
    }
  }
}
