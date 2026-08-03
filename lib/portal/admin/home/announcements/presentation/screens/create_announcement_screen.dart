import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maya_flutter/core/theme/app_theme.dart';
import 'package:maya_flutter/portal/admin/home/announcements/data/models/announcement_model.dart';
import 'package:maya_flutter/portal/admin/home/announcements/presentation/providers/announcements_provider.dart';

class CreateAnnouncementScreen extends ConsumerStatefulWidget {
  const CreateAnnouncementScreen({super.key});

  @override
  ConsumerState<CreateAnnouncementScreen> createState() =>
      _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState
    extends ConsumerState<CreateAnnouncementScreen> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _content = '';
  String _audience = 'Everyone';
  String _priority = 'Normal';
  bool _scheduleForLater = false;
  DateTime _scheduledDate = DateTime.now().add(const Duration(days: 1));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Create Announcement'),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  Text('Announcement Details',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                        labelText: 'Title', border: OutlineInputBorder()),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Title is required'
                        : null,
                    onSaved: (val) => _title = val ?? '',
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Content',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    maxLines: 8,
                    validator: (value) => value == null || value.isEmpty
                        ? 'Content is required'
                        : null,
                    onSaved: (val) => _content = val ?? '',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                              labelText: 'Target Audience',
                              border: OutlineInputBorder()),
                          initialValue: _audience,
                          items: ['Everyone', 'Teachers', 'Parents', 'Students']
                              .map((s) =>
                                  DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (val) => setState(() => _audience = val!),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                              labelText: 'Priority',
                              border: OutlineInputBorder()),
                          initialValue: _priority,
                          items: ['Normal', 'Important', 'Urgent']
                              .map((s) =>
                                  DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (val) => setState(() => _priority = val!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Schedule for Later'),
                    value: _scheduleForLater,
                    onChanged: (val) => setState(() => _scheduleForLater = val),
                  ),
                  if (_scheduleForLater)
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                            context: context,
                            initialDate: _scheduledDate,
                            firstDate: DateTime.now(),
                            lastDate:
                                DateTime.now().add(const Duration(days: 365)));
                        if (picked != null) {
                          setState(() => _scheduledDate = picked);
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                            labelText: 'Scheduled Date',
                            border: OutlineInputBorder()),
                        child: Text(
                            '${_scheduledDate.month}/${_scheduledDate.day}/${_scheduledDate.year}'),
                      ),
                    ),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                          onPressed: () => context.pop(),
                          child: const Text('Cancel')),
                      const SizedBox(width: 16),
                      OutlinedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _formKey.currentState!.save();
                            _submit('Draft');
                          }
                        },
                        child: const Text('Save as Draft'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _formKey.currentState!.save();
                            _submit(
                                _scheduleForLater ? 'Scheduled' : 'Published');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 16),
                        ),
                        child: Text(_scheduleForLater ? 'Schedule' : 'Publish'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit(String status) {
    final newAnnouncement = Announcement(
      id: 'A-${DateTime.now().millisecondsSinceEpoch}',
      title: _title,
      content: _content,
      author: 'Current User', // In a real app, get from Auth provider
      authorRole: 'Admin',
      audience: _audience,
      priority: _priority,
      status: status,
      publishedDate: status == 'Published' ? DateTime.now() : null,
      scheduledDate: status == 'Scheduled' ? _scheduledDate : null,
    );
    ref
        .read(announcementsProvider.notifier)
        .createAnnouncement(newAnnouncement);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Announcement ${status.toLowerCase()} successfully!')));
    context.pop();
  }
}
