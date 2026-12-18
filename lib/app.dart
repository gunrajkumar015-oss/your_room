import 'package:flutter/material.dart';
import 'features/todos/todo_list_screen.dart';

class PlannerApp extends StatelessWidget {
  const PlannerApp({super.key});

  ThemeData _theme(Brightness b) => ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2F6F62), brightness: b),
      );

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Planner',
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        home: const TodoListScreen(),
      );
}
