import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/academics/timetable/presentation/providers/timetable_provider.dart';
import 'package:maya_flutter/portal/admin/academics/timetable/data/models/timetable_model.dart';
import 'package:maya_flutter/portal/admin/academics/timetable/data/models/room_model.dart';
import 'package:maya_flutter/portal/admin/academics/timetable/data/models/period_model.dart';

class AddSessionDialog extends ConsumerStatefulWidget {
  const AddSessionDialog({super.key});

  @override
  ConsumerState<AddSessionDialog> createState() => _AddSessionDialogState();
}

class _AddSessionDialogState extends ConsumerState<AddSessionDialog> {
  final _formKey = GlobalKey<FormState>();

  String _selectedClass = 'Grade 6A';
  String _selectedSubject = 'Mathematics';
  String _selectedTeacher = 'TCH-001';
  String? _selectedRoomId;
  String? _selectedPeriodId;
  int _selectedDay = 1;
  String _selectedType = 'Lecture';

  bool _isSubmitting = false;
  String? _errorMsg;

  @override
  Widget build(BuildContext context) {
    final roomsAsync = ref.watch(timetableRoomsProvider);
    final periodsAsync = ref.watch(timetablePeriodsProvider);

    return AlertDialog(
      title: const Text('Add Session'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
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
              DropdownButtonFormField<String>(
                initialValue: _selectedClass,
                decoration: const InputDecoration(labelText: 'Class'),
                items: ['Grade 6A', 'Grade 6B', 'Grade 7A']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedClass = val!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedSubject,
                decoration: const InputDecoration(labelText: 'Subject'),
                items: ['Mathematics', 'Science', 'History', 'English']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedSubject = val!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedTeacher,
                decoration: const InputDecoration(labelText: 'Teacher'),
                items: ['TCH-001', 'TCH-002', 'TCH-003']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedTeacher = val!),
              ),
              const SizedBox(height: 16),
              roomsAsync.when(
                data: (rooms) => DropdownButtonFormField<String>(
                  initialValue: _selectedRoomId,
                  decoration: const InputDecoration(labelText: 'Room'),
                  items: rooms
                      .map((r) => DropdownMenuItem(
                          value: (r as RoomModel).id, child: Text(r.name)))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedRoomId = val),
                  validator: (val) => val == null ? 'Required' : null,
                ),
                loading: () => const CircularProgressIndicator(),
                error: (err, stack) => Text('Error loading rooms: $err'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _selectedDay,
                decoration: const InputDecoration(labelText: 'Day'),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Monday')),
                  DropdownMenuItem(value: 2, child: Text('Tuesday')),
                  DropdownMenuItem(value: 3, child: Text('Wednesday')),
                  DropdownMenuItem(value: 4, child: Text('Thursday')),
                  DropdownMenuItem(value: 5, child: Text('Friday')),
                ],
                onChanged: (val) => setState(() => _selectedDay = val!),
              ),
              const SizedBox(height: 16),
              periodsAsync.when(
                data: (periods) => DropdownButtonFormField<String>(
                  initialValue: _selectedPeriodId,
                  decoration: const InputDecoration(labelText: 'Period'),
                  items: periods.map((p) {
                    final pd = p as PeriodModel;
                    return DropdownMenuItem(
                        value: pd.id,
                        child: Text(
                            '${pd.name} (${pd.startTime} - ${pd.endTime})'));
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedPeriodId = val;
                      _selectedType = (periods.firstWhere(
                                  (p) => (p as PeriodModel).id == val)
                              as PeriodModel)
                          .type;
                    });
                  },
                  validator: (val) => val == null ? 'Required' : null,
                ),
                loading: () => const CircularProgressIndicator(),
                error: (err, stack) => Text('Error loading periods: $err'),
              ),
            ],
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
      final periodsAsync = ref.read(timetablePeriodsProvider);
      final periods = periodsAsync.value!;
      final period =
          periods.firstWhere((p) => (p as PeriodModel).id == _selectedPeriodId)
              as PeriodModel;

      final session = TimetableSession(
        id: '',
        classId: _selectedClass,
        subjectId: _selectedSubject,
        teacherId: _selectedTeacher,
        roomId: _selectedRoomId!,
        dayOfWeek: _selectedDay,
        startTime: period.startTime,
        endTime: period.endTime,
        type: _selectedType,
      );

      final success =
          await ref.read(timetableProvider.notifier).addSession(session);

      if (success) {
        if (mounted) Navigator.of(context).pop();
      } else {
        setState(() {
          _errorMsg = ref.read(timetableProvider).error ?? 'Unknown error';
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
