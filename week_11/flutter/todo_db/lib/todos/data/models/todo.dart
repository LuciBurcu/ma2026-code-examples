class Todo {
  Todo({this.id, required this.title});

  factory Todo.fromMap(Map<String, Object?> row) {
    return Todo(id: row['id'] as int, title: row['title'] as String);
  }

  final int? id;
  final String title;

  Map<String, Object?> toMap() {
    return {'id': id, 'title': title};
  }
}
