import 'package:flutter_test/flutter_test.dart';
import 'package:your_room/features/todos/todo.dart';

void main() {
  test('monthly repeat keeps the intended day', () {
    var t = Todo(
      id: '1',
      title: 'Rent',
      due: DateTime(2027, 1, 31, 9),
      repeat: Repeat.monthly,
      anchorDay: 31,
    ).toggled();
    expect(t.due, DateTime(2027, 2, 28, 9));
    t = t.toggled();
    expect(t.due, DateTime(2027, 3, 31, 9));
  });

  test('JSON round trip', () {
    final t = Todo(id: '2', title: 'A', subtasks: [Subtask('b', done: true)]);
    expect(Todo.fromJson(t.toJson()).toJson(), t.toJson());
  });
}
