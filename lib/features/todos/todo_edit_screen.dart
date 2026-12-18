import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'todo.dart';
import 'todo_providers.dart';

class TodoEditScreen extends ConsumerStatefulWidget {
  const TodoEditScreen({super.key, this.todo});
  final Todo? todo;

  @override
  ConsumerState<TodoEditScreen> createState() => _State();
}

class _State extends ConsumerState<TodoEditScreen> {
  late final old = widget.todo;
  late final title = TextEditingController(text: old?.title);
  late final notes = TextEditingController(text: old?.notes);
  late final category = TextEditingController(text: old?.category);
  late DateTime? due = old?.due;
  late Priority priority = old?.priority ?? Priority.medium;
  late Repeat repeat = old?.repeat ?? Repeat.none;
  late final subtasks = [
    for (final s in old?.subtasks ?? <Subtask>[]) Subtask.fromJson(s.toJson())
  ];

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    category.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final start = due ?? DateTime.now().add(const Duration(hours: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
        context: context, initialTime: TimeOfDay.fromDateTime(start));
    if (time == null || !mounted) return;
    setState(() => due = DateTime(
        date.year, date.month, date.day, time.hour, time.minute));
  }

  void _error(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    if (title.text.trim().isEmpty) return _error('Enter a title.');
    if (repeat != Repeat.none && due == null) {
      return _error('Set a due date for a repeating todo.');
    }
    await ref.read(todosProvider.notifier).save(Todo(
          id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
          title: title.text.trim(),
          notes: notes.text.trim(),
          category: category.text.trim(),
          due: due,
          priority: priority,
          repeat: repeat,
          anchorDay: due == old?.due ? old?.anchorDay : due?.day,
          subtasks: subtasks.where((s) => s.title.trim().isNotEmpty).toList(),
          done: old?.done ?? false,
        ));
    if (mounted) Navigator.pop(context);
  }

  Widget _chips<T extends Enum>(
          List<T> values, T selected, ValueChanged<T> onPick) =>
      Wrap(spacing: 8, children: [
        for (final v in values)
          ChoiceChip(
            label: Text(v.name[0].toUpperCase() + v.name.substring(1)),
            selected: v == selected,
            onSelected: (_) => setState(() => onPick(v)),
          ),
      ]);

  @override
  Widget build(BuildContext context) {
    final l = MaterialLocalizations.of(context);
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(
        title: Text(old == null ? 'New todo' : 'Edit todo'),
        actions: [
          if (old != null)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                await ref.read(todosProvider.notifier).delete(old!.id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Title')),
              TextField(
                  controller: notes,
                  minLines: 2,
                  maxLines: 6,
                  decoration: const InputDecoration(labelText: 'Notes')),
              TextField(
                  controller: category,
                  decoration: const InputDecoration(labelText: 'Category')),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: Text(due == null
                    ? 'Set due date and time'
                    : '${l.formatFullDate(due!)}, ${TimeOfDay.fromDateTime(due!).format(context)}'),
                onTap: _pickDue,
                trailing: due == null
                    ? null
                    : IconButton(
                        tooltip: 'Clear due date',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() {
                          due = null;
                          repeat = Repeat.none;
                        }),
                      ),
              ),
              const Text('Priority'),
              _chips(Priority.values, priority, (v) => priority = v),
              gap,
              const Text('Repeat'),
              _chips(Repeat.values, repeat, (v) => repeat = v),
              gap,
              const Text('Subtasks'),
              for (final s in subtasks)
                Row(key: ObjectKey(s), children: [
                  Checkbox(
                      value: s.done,
                      onChanged: (v) => setState(() => s.done = v!)),
                  Expanded(
                    child: TextFormField(
                        initialValue: s.title,
                        onChanged: (v) => s.title = v),
                  ),
                  IconButton(
                      tooltip: 'Remove subtask',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => subtasks.remove(s))),
                ]),
              TextButton.icon(
                onPressed: () => setState(() => subtasks.add(Subtask(''))),
                icon: const Icon(Icons.add),
                label: const Text('Add subtask'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
