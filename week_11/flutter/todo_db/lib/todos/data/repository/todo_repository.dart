import 'package:todo_db/todos/data/models/todo.dart';

abstract class TodoRepository {
  Stream<List<Todo>> get todos;

  Future<List<Todo>> getAll();
  Future<void> add(Todo todo);
  Future<void> update(Todo todo);
  Future<void> delete(int id);
}
