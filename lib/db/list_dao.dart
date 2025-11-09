import 'package:sqflite/sqflite.dart';
import 'app_database.dart';

class ListDao {
  final Database _db = AppDatabase.instance.db;

  Future<List<Map<String, Object?>>> getAll() async {
    return _db.query('lists', orderBy: 'updated_at DESC');
  }

  Future<int> insert(String name) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _db.insert('lists', {
      'name': name,
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<int> rename(int id, String name) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _db.update('lists', {'name': name, 'updated_at': now}, where: 'id=?', whereArgs: [id]);
  }

  Future<int> delete(int id) => _db.delete('lists', where: 'id=?', whereArgs: [id]);
}
