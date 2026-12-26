import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import '../models/habit.dart';

/// Reads and writes [Habit]s in a Hive box (key = id, value = JSON string).
class HabitRepository {
  HabitRepository(this._box);

  final Box<String> _box;

  /// All stored habits, in no particular order. A corrupt entry is skipped
  /// (and logged) rather than breaking the whole list.
  List<Habit> getAll() => [
    for (final key in _box.keys) ?_decode(key, _box.get(key)),
  ];

  Habit? getById(String id) => _decode(id, _box.get(id));

  /// Emits whenever the box changes (from this repository or elsewhere,
  /// e.g. a backup import).
  Stream<void> watch() => _box.watch().map((_) {});

  Future<void> upsert(Habit habit) => _box.put(habit.id, jsonEncode(habit));

  Future<void> upsertAll(Iterable<Habit> habits) =>
      _box.putAll({for (final h in habits) h.id: jsonEncode(h)});

  Future<void> delete(String id) => _box.delete(id);

  Future<void> clear() => _box.clear();

  /// Clears the box, then writes [habits]. Not atomic, so callers must fully
  /// validate [habits] before calling.
  Future<void> replaceAll(Iterable<Habit> habits) async {
    await _box.clear();
    await upsertAll(habits);
  }

  Habit? _decode(Object? key, String? raw) {
    if (raw == null) return null;
    try {
      return Habit.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('HabitRepository: skipping corrupt habit "$key": $e');
      return null;
    }
  }
}
