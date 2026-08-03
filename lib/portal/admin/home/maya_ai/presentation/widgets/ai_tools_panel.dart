import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/models/ai_tool_model.dart';
import 'package:maya_flutter/portal/admin/home/maya_ai/data/repositories/maya_ai_repository.dart';
import 'package:maya_flutter/shared/features/auth/presentation/providers/auth_provider.dart';

class AiToolsPanel extends ConsumerStatefulWidget {
  final Function(String output)? onUseResultInChat;

  const AiToolsPanel({super.key, this.onUseResultInChat});

  @override
  ConsumerState<AiToolsPanel> createState() => _AiToolsPanelState();
}

class _AiToolsPanelState extends ConsumerState<AiToolsPanel> {
  String _selectedCategory = 'All';

  void _openToolExecutionModal(AiTool tool) {
    showDialog(
      context: context,
      builder: (ctx) => _ToolExecutionDialog(
          tool: tool, onUseInChat: widget.onUseResultInChat),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final userRole = authState.user?.role ?? 'user';
    final theme = Theme.of(context);

    // Filter tools by role permissions and selected category
    final availableTools = AiToolRegistry.allTools.where((tool) {
      if (tool.requiredRoles.isNotEmpty &&
          !tool.requiredRoles.contains(userRole)) {
        return false;
      }
      if (_selectedCategory != 'All' && tool.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList();

    final categories = [
      'All',
      'Students',
      'Academics',
      'Attendance',
      'Reports',
      'Support',
      'Administration',
      'Insights'
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header & Category bar
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.cardColor,
            border: Border(
                bottom: BorderSide(
                    color: theme.dividerColor.withValues(alpha: 0.15))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.handyman_outlined,
                        color: Color(0xFF3B82F6), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Assistant Workflows & Tools',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                      Text(
                        'Role-authorized automated intelligence generators (${userRole.toUpperCase()} access)',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textTheme.bodySmall?.color
                              ?.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories.map((cat) {
                    final isSelected = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected
                                ? Colors.white
                                : theme.textTheme.bodyMedium?.color,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: const Color(0xFFDB8750),
                        backgroundColor: theme.scaffoldBackgroundColor,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        // Grid of tools
        Expanded(
          child: availableTools.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_outline,
                          size: 48, color: theme.disabledColor),
                      const SizedBox(height: 12),
                      const Text(
                          'No workflow tools authorized for your role in this category.',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text(
                          'Switch categories or contact your system administrator.',
                          style: TextStyle(
                              fontSize: 13, color: theme.disabledColor)),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(24),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 420,
                    mainAxisExtent: 220,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: availableTools.length,
                  itemBuilder: (ctx, index) {
                    final tool = availableTools[index];
                    return _buildToolCard(tool, theme);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildToolCard(AiTool tool, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFDB8750).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child:
                    Icon(tool.icon, color: const Color(0xFFDB8750), size: 22),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.dividerColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tool.category,
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            tool.name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Text(
              tool.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color:
                    theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Output: ${tool.outputDescription}',
                style: TextStyle(
                    fontSize: 11,
                    color: theme.textTheme.bodySmall?.color
                        ?.withValues(alpha: 0.6),
                    fontStyle: FontStyle.italic),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDB8750),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => _openToolExecutionModal(tool),
                child: const Text('Launch Tool',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolExecutionDialog extends ConsumerStatefulWidget {
  final AiTool tool;
  final Function(String output)? onUseInChat;

  const _ToolExecutionDialog({required this.tool, this.onUseInChat});

  @override
  ConsumerState<_ToolExecutionDialog> createState() =>
      _ToolExecutionDialogState();
}

class _ToolExecutionDialogState extends ConsumerState<_ToolExecutionDialog> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String> _selectedValues = {};
  bool _isLoading = false;
  AiToolResult? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final field in widget.tool.inputFields) {
      if (field.type != 'select') {
        _controllers[field.key] = TextEditingController();
      } else if (field.options != null && field.options!.isNotEmpty) {
        _selectedValues[field.key] = field.options!.first;
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _executeTool() async {
    // Validate required
    for (final field in widget.tool.inputFields) {
      if (field.required) {
        if (field.type != 'select' &&
            (_controllers[field.key]?.text.trim().isEmpty ?? true)) {
          setState(() =>
              _error = 'Please fill in the required field: ${field.label}');
          return;
        }
      }
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _result = null;
    });

    final inputMap = <String, String>{};
    for (final field in widget.tool.inputFields) {
      if (field.type == 'select') {
        inputMap[field.key] = _selectedValues[field.key] ?? '';
      } else {
        inputMap[field.key] = _controllers[field.key]?.text.trim() ?? '';
      }
    }

    try {
      final repo = ref.read(mayaAiRepositoryProvider);
      final res = await repo.executeAiTool(widget.tool.id, inputMap);
      if (mounted) {
        setState(() {
          _isLoading = false;
          _result = res;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  void _copyResult() {
    if (_result == null) return;
    Clipboard.setData(ClipboardData(text: _result!.output));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Result copied to clipboard'),
          behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dialog Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDB8750).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.tool.icon,
                        color: const Color(0xFFDB8750), size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.tool.name,
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: theme.textTheme.bodyLarge?.color)),
                        Text(widget.tool.description,
                            style: TextStyle(
                                fontSize: 12,
                                color: theme.textTheme.bodySmall?.color
                                    ?.withValues(alpha: 0.8))),
                      ],
                    ),
                  ),
                  IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context)),
                ],
              ),
              const Divider(height: 32),

              // Inputs & Results view
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_result == null) ...[
                        const Text('Required Workflow Inputs:',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        for (final field in widget.tool.inputFields) ...[
                          Row(
                            children: [
                              Text(field.label,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                              if (field.required)
                                const Text(' *',
                                    style: TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (field.type == 'select')
                            DropdownButtonFormField<String>(
                              initialValue: _selectedValues[field.key],
                              items: field.options
                                  ?.map((opt) => DropdownMenuItem(
                                      value: opt,
                                      child: Text(opt,
                                          style:
                                              const TextStyle(fontSize: 13))))
                                  .toList(),
                              onChanged: (val) => setState(
                                  () => _selectedValues[field.key] = val!),
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                              ),
                            )
                          else if (field.type == 'textarea')
                            TextField(
                              controller: _controllers[field.key],
                              maxLines: 4,
                              decoration: InputDecoration(
                                hintText: field.hint,
                                hintStyle: const TextStyle(fontSize: 13),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.all(14),
                              ),
                            )
                          else
                            TextField(
                              controller: _controllers[field.key],
                              decoration: InputDecoration(
                                hintText: field.hint,
                                hintStyle: const TextStyle(fontSize: 13),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                              ),
                            ),
                          const SizedBox(height: 16),
                        ],
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(_error!,
                                style: const TextStyle(
                                    color: Colors.red, fontSize: 13)),
                          ),
                      ] else ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.check_circle,
                                    color: Colors.green, size: 20),
                                SizedBox(width: 8),
                                Text('Generated Workflow Result',
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green)),
                              ],
                            ),
                            Text(
                              DateFormat.jm().format(_result!.timestamp),
                              style: TextStyle(
                                  fontSize: 12,
                                  color: theme.textTheme.bodySmall?.color
                                      ?.withValues(alpha: 0.6)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: theme.brightness == Brightness.dark
                                ? const Color(0xFF1E2430)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: const Color(0xFF3B82F6)
                                    .withValues(alpha: 0.3)),
                          ),
                          child: SelectableText(
                            _result!.output,
                            style: TextStyle(
                                fontSize: 14,
                                height: 1.6,
                                color: theme.textTheme.bodyLarge?.color),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
              // Bottom Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_result != null) ...[
                    OutlinedButton.icon(
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Run Again'),
                      onPressed: () => setState(() => _result = null),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.copy, size: 16),
                      label: const Text('Copy'),
                      onPressed: _copyResult,
                    ),
                    const SizedBox(width: 10),
                    if (widget.onUseInChat != null)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.chat_outlined, size: 16),
                        label: const Text('Send to Chat'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3B82F6),
                            foregroundColor: Colors.white),
                        onPressed: () {
                          widget.onUseInChat!(
                              'Based on the ${_result!.toolName} result:\n\n${_result!.output}\n\nWhat are our immediate next steps?');
                          Navigator.pop(context);
                        },
                      ),
                  ] else ...[
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel')),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      icon: _isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.auto_awesome, size: 16),
                      label:
                          Text(_isLoading ? 'Generating...' : 'Execute Tool'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDB8750),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 14),
                      ),
                      onPressed: _isLoading ? null : _executeTool,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
