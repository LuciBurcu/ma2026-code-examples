import 'package:material_ui/material_ui.dart';

import 'package:todo_db/todos/data/models/todo.dart';
import 'package:todo_db/todos/presentation/viewmodels/todo_list_view_model.dart';
import 'package:todo_db/todos/presentation/widgets/rename_dialog.dart';
import 'package:todo_db/todos/data/repository/todo_repository.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key, required this.repository});

  final TodoRepository repository;

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  late final viewModel = TodoListViewModel(widget.repository);
  final _title = TextEditingController();

  @override
  void initState() {
    super.initState();
    viewModel.start();
  }

  @override
  void dispose() {
    viewModel.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _rename(Todo todo) async {
    final title = await showDialog<String>(
      context: context,
      builder: (context) => RenameDialog(title: todo.title),
    );
    if (title != null && title.isNotEmpty) {
      await viewModel.rename(todo, title);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Todos')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          final error = viewModel.error;
          final todos = viewModel.todos;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _title,
                        decoration: const InputDecoration(
                          labelText: 'New todo',
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        if (_title.text.isEmpty) return;
                        viewModel.add(_title.text);
                        _title.clear();
                      },
                    ),
                  ],
                ),
              ),
              if (error != null)
                Padding(padding: const EdgeInsets.all(16), child: Text(error)),
              Expanded(
                child: ListView.builder(
                  itemCount: todos.length,
                  itemBuilder: (context, i) {
                    final todo = todos[i];
                    return ListTile(
                      leading: Text('${todo.id}'),
                      title: Text(todo.title),
                      onTap: () => _rename(todo),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          final id = todo.id;
                          if (id != null) viewModel.delete(id);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
