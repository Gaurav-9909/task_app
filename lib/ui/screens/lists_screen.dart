import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/list_provider.dart';
import 'tasks_screen.dart';
import 'search_screen.dart';

class ListsScreen extends ConsumerWidget {
  const ListsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(listsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Lists'),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, SearchScreen.route),
            icon: const Icon(Icons.search),
            tooltip: 'Global Search',
          )
        ],
      ),
      body: lists.when(
        data: (items) => items.isEmpty
            ? const Center(child: Text('Create your first list'))
            : ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final l = items[i];
            return ListTile(
              title: Text(l.name),
              subtitle: Text('Updated: ${l.updatedAt}'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TasksScreen(listId: l.id, listName: l.name))),
              trailing: PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'rename') _rename(context, ref, l.id, l.name);
                  if (v == 'delete') ref.read(listsProvider.notifier).remove(l.id);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'rename', child: Text('Rename')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context, ref),
        label: const Text('New List'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final name = await _prompt(context, 'New Task name');
    if (name != null && name.trim().isNotEmpty) {
      await ref.read(listsProvider.notifier).add(name.trim());
    }
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, int id, String old) async {
    final name = await _prompt(context, 'Rename Task', initial: old);
    if (name != null && name.trim().isNotEmpty) {
      await ref.read(listsProvider.notifier).rename(id, name.trim());
    }
  }

  Future<String?> _prompt(BuildContext context, String title, {String? initial}) {
    final ctl = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctl, autofocus: true, decoration: const InputDecoration(labelText: 'Name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, ctl.text), child: const Text('Save')),
        ],
      ),
    );
  }
}
