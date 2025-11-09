import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../widgets/task_tile.dart';
import 'task_editor_screen.dart';

class TasksScreen extends ConsumerWidget {
  final int listId;
  final String listName;
  const TasksScreen({super.key, required this.listId, required this.listName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);
    final tasks = ref.watch(tasksProvider(listId));
    return Scaffold(
      appBar: AppBar(
        title: Text(listName),
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<int?>(
              value: filter.status,
              hint: const Text('Status'),
              onChanged: (v) => ref.read(taskFilterProvider.notifier).state = filter.copyWith(status: v),
              items: const [
                DropdownMenuItem(value: null, child: Text('All')),
                DropdownMenuItem(value: 0, child: Text('Todo')),
                DropdownMenuItem(value: 1, child: Text('In Progress')),
                DropdownMenuItem(value: 2, child: Text('Done')),
              ],
            ),
          ),
          const SizedBox(width: 12),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: filter.sort,
              onChanged: (v) => ref.read(taskFilterProvider.notifier).state = filter.copyWith(sort: v),
              items: const [
                DropdownMenuItem(value: 'updated', child: Text('Sort: Updated')),
                DropdownMenuItem(value: 'due', child: Text('Sort: Due Date')),
                DropdownMenuItem(value: 'priority', child: Text('Sort: Priority')),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: tasks.when(
        data: (items) => items.isEmpty
            ? const Center(child: Text('No tasks yet'))
            : ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) => TaskTile(
            task: items[i],
            onToggle: () => ref.read(tasksProvider(listId).notifier).toggleDone(items[i]),
            onTap: () async {
              final updated = await Navigator.push(context, MaterialPageRoute(
                builder: (_) => TaskEditorScreen(existing: items[i]),
              ));
              if (updated == true) ref.read(tasksProvider(listId).notifier).refresh();
            },
            onDelete: () => ref.read(tasksProvider(listId).notifier).remove(items[i].id),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.push(context, MaterialPageRoute(
            builder: (_) => TaskEditorScreen(listId: listId),
          ));
          if (created == true) ref.read(tasksProvider(listId).notifier).refresh();
        },
        label: const Text('New Task'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
