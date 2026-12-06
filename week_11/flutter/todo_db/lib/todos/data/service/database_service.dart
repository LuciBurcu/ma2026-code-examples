import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

Future<Database> openTodoDatabase() async {
  final path = join(await getDatabasesPath(), 'todos.db');
  return openDatabase(
    path,
    version: 1,
    onCreate: (db, version) {
      return db.execute(
        'CREATE TABLE todos('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'title TEXT NOT NULL)',
      );
    },
  );
}

class DatabaseService {
  DatabaseService(this._db);

  final Database _db;

  Future<List<Map<String, Object?>>> getAll() {
    return _db.query('todos');
  }

  Future<int> insert(Map<String, Object?> row) {
    return _db.insert('todos', row);
  }

  Future<int> update(Map<String, Object?> row) {
    return _db.update('todos', row, where: 'id = ?', whereArgs: [row['id']]);
  }

  Future<int> delete(int id) {
    return _db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }
}
