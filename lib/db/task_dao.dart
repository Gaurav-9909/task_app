import 'package:sqflite/sqflite.dart';
import 'app_database.dart';

class TaskDao {
  final Database _db = AppDatabase.instance.db;

  Future<List<Map<String, Object?>>> getByList(int listId, {int? status, String? sort}) async {
    final where = 'list_id=? AND is_deleted=0';
    final args = [listId];
    final orderBy = switch (sort) {
      'due' => 'CASE WHEN due_date IS NULL THEN 1 ELSE 0 END, due_date ASC, priority DESC',
      'priority' => 'priority DESC, updated_at DESC',
      _ => 'updated_at DESC'
    };
    return _db.query('tasks',
        where: status == null ? where : '$where AND status=?',
        whereArgs: status == null ? args : [...args, status],
        orderBy: orderBy);
  }

  Future<List<Map<String, Object?>>> search(String query) async {
    final like = '%$query%';
    return _db.query('tasks',
        where: 'is_deleted=0 AND (title LIKE ? OR tags LIKE ?)',
        whereArgs: [like, like],
        orderBy: 'updated_at DESC');
  }

  Future<int> insert(Map<String, Object?> values) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    values['created_at'] = now;
    values['updated_at'] = now;
    return _db.insert('tasks', values);
  }

  Future<int> update(int id, Map<String, Object?> values) async {
    values['updated_at'] = DateTime.now().millisecondsSinceEpoch;
    return _db.update('tasks', values, where: 'id=?', whereArgs: [id]);
  }

  Future<int> softDelete(int id) async =>
      _db.update('tasks', {'is_deleted': 1, 'updated_at': DateTime.now().millisecondsSinceEpoch},
          where: 'id=?', whereArgs: [id]);
}
