import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:todo_db/todos/data/service/database_service.dart';
import 'package:todo_db/todos/data/models/todo.dart';
import 'package:todo_db/todos/presentation/viewmodels/todo_list_view_model.dart';
import 'package:todo_db/todos/data/repository/local_todo_repository.dart';

Future<Database> openTestDatabase() {
  return databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      singleInstance: false,
      version: 1,
      onCreate: (db, version) => db.execute(
        'CREATE TABLE todos('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'title TEXT NOT NULL)',
      ),
    ),
  );
}

void main() {
  sqfliteFfiInit();

  test('the view model sees every change', () async {
    final repository = LocalTodoRepository(
      DatabaseService(await openTestDatabase()),
    );
    final viewModel = TodoListViewModel(repository);
    await viewModel.start();
    await pumpEventQueue();
    expect(viewModel.todos, isEmpty);

    await viewModel.add('Buy milk');
    await viewModel.add('Call mom');
    await pumpEventQueue();
    expect(viewModel.todos.map((t) => t.title), ['Buy milk', 'Call mom']);
    expect(viewModel.todos.map((t) => t.id), [1, 2]);

    await viewModel.rename(viewModel.todos.first, 'Buy oat milk');
    await pumpEventQueue();
    expect(viewModel.todos.first.title, 'Buy oat milk');

    await viewModel.delete(1);
    await pumpEventQueue();
    expect(viewModel.todos.map((t) => t.title), ['Call mom']);
    viewModel.dispose();
  });

  test('update without where changes every row', () async {
    final db = await openTestDatabase();
    await db.insert('todos', Todo(title: 'Buy milk').toMap());
    await db.insert('todos', Todo(title: 'Call mom').toMap());
    final changed = await db.update('todos', {'title': 'Buy bread'});
    expect(changed, 2);
  });

  test('string interpolation lets a title delete every row', () async {
    final db = await openTestDatabase();
    await db.insert('todos', Todo(title: 'Buy milk').toMap());
    await db.insert('todos', Todo(title: 'Call mom').toMap());
    const title = "' OR 1=1 --";
    final deleted = await db.delete('todos', where: "title = '$title'");
    expect(deleted, 2);
  });

  test('await getAll before listen misses the first list', () async {
    final repository = LocalTodoRepository(
      DatabaseService(await openTestDatabase()),
    );
    await repository.add(Todo(title: 'Buy milk'));
    final seen = <List<Todo>>[];
    await repository.getAll();
    repository.todos.listen(seen.add);
    await Future<void>.delayed(Duration.zero);
    expect(seen, isEmpty);
  });

  test('a null title fails the insert', () async {
    final db = await openTestDatabase();
    expect(
      db.insert('todos', {'title': null}),
      throwsA(isA<DatabaseException>()),
    );
  });
}
