import '../models/task.dart';
import '../db/task_dao.dart';

class TaskRepository {
  final _dao = TaskDao();

  Future<List<Task>> byList(int listId, {int? status, String? sort}) async {
    final rows = await _dao.getByList(listId, status: status, sort: sort);
    return rows.map((e) => Task.fromMap(e)).toList();
  }

  Future<List<Task>> search(String q) async {
    final rows = await _dao.search(q);
    return rows.map((e) => Task.fromMap(e)).toList();
  }

  Future<Task> create({
    required int listId,
    required String title,
    String? description,
    DateTime? dueDate,
    int priority = 1,
    TaskStatus status = TaskStatus.todo,
    List<String> tags = const [],
  }) async {
    final id = await _dao.insert({
      'list_id': listId,
      'title': title,
      'description': description,
      'due_date': dueDate?.millisecondsSinceEpoch,
      'priority': priority,
      'status': status.index,
      'tags': tags.join(','),
      'is_deleted': 0,
    });
    final now = DateTime.now();
    return Task(
      id: id,
      listId: listId,
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      status: status,
      tags: tags,
      createdAt: now,
      updatedAt: now,
      isDeleted: false,
    );
  }

  Future<void> update(Task task) async {
    await _dao.update(task.id, task.toMap());
  }

  Future<void> remove(int id) async {
    await _dao.softDelete(id);
  }
}
