enum Priority { low, medium, high }

enum Repeat { none, daily, weekly, monthly }

class Subtask {
  Subtask(this.title, {this.done = false});
  String title;
  bool done;

  Map<String, dynamic> toJson() => {'title': title, 'done': done};
  factory Subtask.fromJson(Map j) =>
      Subtask(j['title'] as String, done: j['done'] as bool);
}

class Todo {
  Todo({
    required this.id,
    required this.title,
    this.notes = '',
    this.due,
    this.priority = Priority.medium,
    this.category = '',
    this.subtasks = const [],
    this.repeat = Repeat.none,
    this.anchorDay,
    this.done = false,
  });

  final String id, title, notes, category;
  final DateTime? due;
  final Priority priority;
  final List<Subtask> subtasks;
  final Repeat repeat;

  /// Intended day of month, so 31 Jan -> 28 Feb -> 31 Mar.
  final int? anchorDay;
  final bool done;

  bool get isOverdue =>
      !done && due != null && due!.isBefore(DateTime.now());

  /// A repeating todo moves to its next date instead of closing.
  Todo toggled() {
    if (done || due == null || repeat == Repeat.none) {
      return _copy(due: due, done: !done, subtasks: subtasks);
    }
    return _copy(
      due: nextDue(),
      done: false,
      subtasks: [for (final s in subtasks) Subtask(s.title)],
    );
  }

  DateTime nextDue() {
    final d = due!;
    // Calendar arithmetic keeps the clock time across DST changes.
    DateTime at(int y, int m, int day) =>
        DateTime(y, m, day, d.hour, d.minute);
    switch (repeat) {
      case Repeat.daily:
        return at(d.year, d.month, d.day + 1);
      case Repeat.weekly:
        return at(d.year, d.month, d.day + 7);
      case Repeat.monthly:
        final last = DateTime(d.year, d.month + 2, 0).day;
        final want = anchorDay ?? d.day;
        return at(d.year, d.month + 1, want > last ? last : want);
      case Repeat.none:
        return d;
    }
  }

  Todo _copy({DateTime? due, required bool done, required List<Subtask> subtasks}) =>
      Todo(
        id: id,
        title: title,
        notes: notes,
        due: due,
        priority: priority,
        category: category,
        subtasks: subtasks,
        repeat: repeat,
        anchorDay: anchorDay,
        done: done,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'due': due?.toIso8601String(),
        'priority': priority.name,
        'category': category,
        'subtasks': [for (final s in subtasks) s.toJson()],
        'repeat': repeat.name,
        'anchorDay': anchorDay,
        'done': done,
      };

  factory Todo.fromJson(Map j) => Todo(
        id: j['id'] as String,
        title: j['title'] as String,
        notes: j['notes'] as String,
        due: j['due'] == null ? null : DateTime.parse(j['due'] as String),
        priority: Priority.values.byName(j['priority'] as String),
        category: j['category'] as String,
        subtasks: [
          for (final s in j['subtasks'] as List) Subtask.fromJson(s as Map)
        ],
        repeat: Repeat.values.byName(j['repeat'] as String),
        anchorDay: j['anchorDay'] as int?,
        done: j['done'] as bool,
      );
}
