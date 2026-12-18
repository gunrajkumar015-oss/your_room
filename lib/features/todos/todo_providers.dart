import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage.dart';
import 'todo.dart';

final todosProvider =
    NotifierProvider<TodosNotifier, List<Todo>>(TodosNotifier.new);

class TodosNotifier extends Notifier<List<Todo>> {
  @override
  List<Todo> build() => _load();

  List<Todo> _load() {
    final list = Storage.todos.values.map(Todo.fromJson).toList();
    list.sort((a, b) {
      if (a.done != b.done) return a.done ? 1 : -1;
      final x = a.due, y = b.due;
      if (x != y) {
        if (x == null) return 1;
        if (y == null) return -1;
        return x.compareTo(y);
      }
      return b.priority.index - a.priority.index;
    });
    return list;
  }

  Future<void> save(Todo t) async {
    await Storage.todos.put(t.id, t.toJson());
    state = _load();
  }

  Future<void> delete(String id) async {
    await Storage.todos.delete(id);
    state = _load();
  }
}
