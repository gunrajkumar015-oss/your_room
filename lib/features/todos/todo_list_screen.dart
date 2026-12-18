import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'todo.dart';
import 'todo_edit_screen.dart';
import 'todo_providers.dart';

class TodoListScreen extends ConsumerWidget {
  const TodoListScreen({super.key});

  void _open(BuildContext context, [Todo? todo]) => Navigator.push(context,
      MaterialPageRoute(builder: (_) => TodoEditScreen(todo: todo)));

  String _subtitle(BuildContext context, Todo t) {
    final l = MaterialLocalizations.of(context);
    return [
      if (t.isOverdue) 'Overdue',
      if (t.due != null)
        '${l.formatMediumDate(t.due!)}, ${TimeOfDay.fromDateTime(t.due!).format(context)}',
      if (t.category.isNotEmpty) t.category,
      if (t.repeat != Repeat.none) 'Repeats ${t.repeat.name}',
      if (t.subtasks.isNotEmpty)
        '${t.subtasks.where((s) => s.done).length} of ${t.subtasks.length} steps',
    ].join(', ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todosProvider);
    final notifier = ref.read(todosProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Todos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(context),
        icon: const Icon(Icons.add),
        label: const Text('Add todo'),
      ),
      body: todos.isEmpty
          ? const Center(child: Text('Nothing yet. Add your first todo.'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: todos.length,
              itemBuilder: (context, i) {
                final t = todos[i];
                final sub = _subtitle(context, t);
                return Dismissible(
                  key: ValueKey(t.id),
                  background: ColoredBox(color: scheme.errorContainer),
                  onDismissed: (_) {
                    notifier.delete(t.id);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Deleted “${t.title}”'),
                      persist: false,
                      action: SnackBarAction(
                          label: 'Undo', onPressed: () => notifier.save(t)),
                    ));
                  },
                  child: ListTile(
                    onTap: () => _open(context, t),
                    leading: Checkbox(
                      value: t.done,
                      side: BorderSide(
                        width: 2,
                        color: switch (t.priority) {
                          Priority.high => scheme.error,
                          Priority.medium => scheme.primary,
                          Priority.low => scheme.outline,
                        },
                      ),
                      onChanged: (_) => notifier.save(t.toggled()),
                    ),
                    title: Text(t.title,
                        style: t.done
                            ? const TextStyle(
                                decoration: TextDecoration.lineThrough)
                            : null),
                    subtitle: sub.isEmpty
                        ? null
                        : Text(sub,
                            style: t.isOverdue
                                ? TextStyle(color: scheme.error)
                                : null),
                  ),
                );
              },
            ),
    );
  }
}
