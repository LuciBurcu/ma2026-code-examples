import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:todo_db/todos/data/models/todo.dart';
import 'package:todo_db/todos/data/repository/todo_repository.dart';

class TodoListViewModel extends ChangeNotifier {
  TodoListViewModel(this._repository);

  final TodoRepository _repository;
  StreamSubscription<List<Todo>>? _subscription;

  List<Todo> todos = [];
  String? error;

  Future<void> start() async {
    _subscription = _repository.todos.listen((todos) {
      this.todos = todos;
      notifyListeners();
    });
    try {
      await _repository.getAll();
    } catch (e) {
      error = 'Could not load todos';
      notifyListeners();
    }
  }

  Future<void> add(String title) async {
    try {
      await _repository.add(Todo(title: title));
    } catch (e) {
      error = 'Could not save the todo';
      notifyListeners();
    }
  }

  Future<void> rename(Todo todo, String title) async {
    try {
      await _repository.update(Todo(id: todo.id, title: title));
    } catch (e) {
      error = 'Could not update the todo';
      notifyListeners();
    }
  }

  Future<void> delete(int id) async {
    try {
      await _repository.delete(id);
    } catch (e) {
      error = 'Could not delete the todo';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
