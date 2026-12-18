import 'package:hive_ce_flutter/hive_flutter.dart';

/// Boxes hold plain JSON maps: no code generation, and easy to back up.
class Storage {
  static const todoBox = 'todos';

  static Future<void> init() async {
    // Uses the app documents directory, not the cache.
    await Hive.initFlutter();
    await Hive.openBox<Map>(todoBox);
  }

  static Box<Map> get todos => Hive.box<Map>(todoBox);
}
