import 'package:flutter/material.dart';
import '../../models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback? onToggle;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  const TaskTile({super.key, required this.task, this.onToggle, this.onTap, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Checkbox(
        value: task.status == TaskStatus.done,
        onChanged: onToggle == null ? null : (_) => onToggle!(),
      ),
      title: Text(
        task.title,
        style: task.status == TaskStatus.done ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
      ),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if ((task.description ?? '').isNotEmpty) Text(task.description!),
        Row(children: [
          if (task.dueDate != null) const Icon(Icons.event, size: 16),
          if (task.dueDate != null) const SizedBox(width: 4),
          if (task.dueDate != null) Text(task.dueDate!.toLocal().toString().split(' ').first),
          const SizedBox(width: 12),
          const Icon(Icons.flag, size: 16),
          const SizedBox(width: 4),
          Text(_prioLabel(task.priority)),
        ]),
        if (task.tags.isNotEmpty)
          Wrap(spacing: 6, children: task.tags.map((t) => Chip(label: Text(t))).toList()),
      ]),
      onTap: onTap,
      trailing: onDelete == null ? null : IconButton(icon: const Icon(Icons.delete_outline), onPressed: onDelete),
    );
  }

  String _prioLabel(int p) => switch (p) { 0 => 'Low', 2 => 'High', _ => 'Normal' };
}
