import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../repository/task_repository.dart';

final taskRepositoryProvider = Provider((ref) => TaskRepository());

class TaskFilter {
  final int? status;
  final String sort;
  const TaskFilter({this.status, this.sort = 'updated'});
  TaskFilter copyWith({int? status, String? sort}) =>
      TaskFilter(status: status ?? this.status, sort: sort ?? this.sort);
}

final taskFilterProvider = StateProvider<TaskFilter>((ref) => const TaskFilter());


final tasksProvider =
AsyncNotifierProviderFamily<TasksNotifier, List<Task>, int>(() => TasksNotifier());

class TasksNotifier extends FamilyAsyncNotifier<List<Task>, int> {
  int get _listId => arg;

  @override
  Future<List<Task>> build(int listId) async {

    return _load();
  }

  Future<List<Task>> _load() async {
    final repo = ref.read(taskRepositoryProvider);
    final filter = ref.watch(taskFilterProvider);
    return repo.byList(_listId, status: filter.status, sort: filter.sort);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<void> add({
    required String title,
    String? description,
    DateTime? dueDate,
    int priority = 1,
    TaskStatus status = TaskStatus.todo,
    List<String> tags = const [],
  }) async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.create(
      listId: _listId,
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      status: status,
      tags: tags,
    );
    await refresh();
  }

  Future<void> toggleDone(Task t) async {
    final repo = ref.read(taskRepositoryProvider);
    final newStatus = t.status == TaskStatus.done ? TaskStatus.todo : TaskStatus.done;
    await repo.update(t.copyWith(status: newStatus));
    await refresh();
  }


  Future<void> updateTask(Task t) async {
    await ref.read(taskRepositoryProvider).update(t);
    await refresh();
  }

  Future<void> remove(int id) async {
    await ref.read(taskRepositoryProvider).remove(id);
    await refresh();
  }
}
