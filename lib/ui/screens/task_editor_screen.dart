import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/task.dart';
import '../../providers/task_provider.dart';

class TaskEditorScreen extends ConsumerStatefulWidget {
  final int? listId;
  final Task? existing;
  const TaskEditorScreen({super.key, this.listId, this.existing})
      : assert(listId != null || existing != null, 'listId or existing required');

  @override
  ConsumerState<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends ConsumerState<TaskEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtl = TextEditingController();
  final _descCtl = TextEditingController();
  final _tagsCtl = TextEditingController();
  DateTime? _due;
  int _priority = 1;
  TaskStatus _status = TaskStatus.todo;

  @override
  void initState() {
    super.initState();
    final t = widget.existing;
    if (t != null) {
      _titleCtl.text = t.title;
      _descCtl.text = t.description ?? '';
      _tagsCtl.text = t.tags.join(', ');
      _due = t.dueDate;
      _priority = t.priority;
      _status = t.status;
    }
  }

  @override
  void dispose() {
    _titleCtl.dispose();
    _descCtl.dispose();
    _tagsCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Task' : 'New Task')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtl,
              decoration: const InputDecoration(labelText: 'Title *'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtl,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Due date'),
                    child: Row(
                      children: [
                        Text(_due == null ? 'None' : _due!.toLocal().toString().split(' ').first),
                        const Spacer(),
                        IconButton(
                          onPressed: () async {
                            final now = DateTime.now();
                            final picked = await showDatePicker(
                              context: context,
                              firstDate: now.subtract(const Duration(days: 365 * 5)),
                              lastDate: now.add(const Duration(days: 365 * 5)),
                              initialDate: _due ?? now,
                            );
                            if (picked != null) setState(() => _due = picked);
                          },
                          icon: const Icon(Icons.date_range),
                        ),
                        if (_due != null)
                          IconButton(onPressed: () => setState(() => _due = null), icon: const Icon(Icons.clear)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: _priority,
              items: const [
                DropdownMenuItem(value: 0, child: Text('Low')),
                DropdownMenuItem(value: 1, child: Text('Normal')),
                DropdownMenuItem(value: 2, child: Text('High')),
              ],
              onChanged: (v) => setState(() => _priority = v ?? 1),
              decoration: const InputDecoration(labelText: 'Priority'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TaskStatus>(
              value: _status,
              items: const [
                DropdownMenuItem(value: TaskStatus.todo, child: Text('Todo')),
                DropdownMenuItem(value: TaskStatus.inProgress, child: Text('In Progress')),
                DropdownMenuItem(value: TaskStatus.done, child: Text('Done')),
              ],
              onChanged: (v) => setState(() => _status = v ?? TaskStatus.todo),
              decoration: const InputDecoration(labelText: 'Status'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tagsCtl,
              decoration: const InputDecoration(labelText: 'Tags (comma separated)'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(isEdit ? 'Save Changes' : 'Create Task'),
            )
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;


    if (_due != null) {
      final pastLimit = DateTime.now().subtract(const Duration(days: 365 * 50));
      if (_due!.isBefore(pastLimit)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please choose a sane due date.')));
        }
        return;
      }
    }

    final tags = _tagsCtl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    if (widget.existing == null) {
      final listId = widget.listId!;
      await ref.read(tasksProvider(listId).notifier).add(
        title: _titleCtl.text.trim(),
        description: _descCtl.text.trim().isEmpty ? null : _descCtl.text.trim(),
        dueDate: _due,
        priority: _priority,
        status: _status,
        tags: tags,
      );
    } else {
      final t = widget.existing!;
      await ref.read(tasksProvider(t.listId).notifier).updateTask(
        t.copyWith(
          title: _titleCtl.text.trim(),
          description: _descCtl.text.trim().isEmpty ? null : _descCtl.text.trim(),
          dueDate: _due,
          priority: _priority,
          status: _status,
          tags: tags,
        ),
      );
    }

    if (mounted) Navigator.pop(context, true);
  }
}
