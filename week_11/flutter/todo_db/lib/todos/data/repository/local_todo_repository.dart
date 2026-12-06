import 'dart:async';

import 'package:todo_db/todos/data/models/todo.dart';
import 'package:todo_db/todos/data/repository/todo_repository.dart';
import 'package:todo_db/todos/data/service/database_service.dart';

class LocalTodoRepository implements TodoRepository {
  LocalTodoRepository(this._service);

  final DatabaseService _service;
  final _controller = StreamController<List<Todo>>.broadcast();

  @override
  Stream<List<Todo>> get todos => _controller.stream;

  @override
  Future<List<Todo>> getAll() async {
    final rows = await _service.getAll();
    final todos = rows.map(Todo.fromMap).toList();
    _controller.add(todos);
    return todos;
  }

  @override
  Future<void> add(Todo todo) async {
    await _service.insert(todo.toMap());
    await getAll();
  }

  @override
  Future<void> update(Todo todo) async {
    await _service.update(todo.toMap());
    await getAll();
  }

  @override
  Future<void> delete(int id) async {
    await _service.delete(id);
    await getAll();
  }
}
