import '../models/task_list.dart';
import '../db/list_dao.dart';

class ListRepository {
  final _dao = ListDao();

  Future<List<TaskList>> all() async {
    final rows = await _dao.getAll();
    return rows.map((e) => TaskList.fromMap(e)).toList();
  }

  Future<TaskList> create(String name) async {
    final id = await _dao.insert(name);
    final now = DateTime.now();
    return TaskList(id: id, name: name, createdAt: now, updatedAt: now);
  }

  Future<void> rename(int id, String name) async {
    await _dao.rename(id, name);
  }

  Future<void> delete(int id) async {
    await _dao.delete(id);
  }
}
