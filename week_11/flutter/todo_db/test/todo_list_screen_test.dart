import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo_db/todos/data/models/todo.dart';
import 'package:todo_db/todos/presentation/screens/todo_list_screen.dart';
import 'package:todo_db/todos/data/repository/todo_repository.dart';

class FakeTodoRepository implements TodoRepository {
  final _controller = StreamController<List<Todo>>.broadcast();
  final _todos = <Todo>[];
  var _nextId = 1;

  @override
  Stream<List<Todo>> get todos => _controller.stream;

  @override
  Future<List<Todo>> getAll() async {
    final todos = List.of(_todos);
    _controller.add(todos);
    return todos;
  }

  @override
  Future<void> add(Todo todo) async {
    _todos.add(Todo(id: _nextId++, title: todo.title));
    await getAll();
  }

  @override
  Future<void> update(Todo todo) async {
    final i = _todos.indexWhere((t) => t.id == todo.id);
    _todos[i] = todo;
    await getAll();
  }

  @override
  Future<void> delete(int id) async {
    _todos.removeWhere((t) => t.id == id);
    await getAll();
  }
}

void main() {
  testWidgets('add, rename and delete a todo', (tester) async {
    final repository = FakeTodoRepository();
    await tester.pumpWidget(
      MaterialApp(home: TodoListScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Buy milk');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);

    await tester.tap(find.text('Buy milk'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Buy oat milk');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Buy oat milk'), findsOneWidget);

    await tester.tap(find.text('Buy oat milk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();
    expect(find.text('Buy oat milk'), findsNothing);
  });
}
