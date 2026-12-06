// Week 11: streams and a local database.
// Run it on an emulator or a phone: sqflite needs Android or iOS.

import 'package:material_ui/material_ui.dart';

import 'package:todo_db/todos/data/repository/local_todo_repository.dart';
import 'package:todo_db/todos/data/service/database_service.dart';
import 'package:todo_db/todos/presentation/screens/todo_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await openTodoDatabase();
  final repository = LocalTodoRepository(DatabaseService(db));
  runApp(MaterialApp(home: TodoListScreen(repository: repository)));
}
