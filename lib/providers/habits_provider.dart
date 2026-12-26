import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/date_utils.dart';
import '../data/models/habit.dart';
import '../data/repositories/habit_repository.dart';
import 'repository_providers.dart';
import 'today_provider.dart';

/// All habits, oldest first.
final habitsProvider = NotifierProvider<HabitsNotifier, List<Habit>>(
  HabitsNotifier.new,
);

class HabitsNotifier extends Notifier<List<Habit>> {
  HabitRepository get _repo => ref.read(habitRepositoryProvider);
  DateTime _now() => ref.read(clockProvider)();

  @override
  List<Habit> build() {
    final repo = ref.watch(habitRepositoryProvider);
    // Keep in sync with writes made outside this notifier (e.g. imports).
    final sub = repo.watch().listen((_) => _reload());
    ref.onDispose(sub.cancel);
    return _load(repo);
  }

  void _reload() {
    if (ref.mounted) state = _load(_repo);
  }

  /// The box is ordered by random id, so sort by creation (id breaks ties).
  static List<Habit> _load(HabitRepository repo) => repo.getAll()
    ..sort((a, b) {
      final byAge = a.createdAt.compareTo(b.createdAt);
      return byAge != 0 ? byAge : a.id.compareTo(b.id);
    });

  /// Creates and stores a new habit; returns it.
  Future<Habit> add({
    required String name,
    required String emoji,
    required int color,
  }) async {
    final habit = Habit.create(
      name: name.trim(),
      emoji: emoji,
      color: color,
      now: _now(),
    );
    await _repo.upsert(habit);
    _reload();
    return habit;
  }

  /// Changes how a habit looks; its done days stay.
  Future<void> edit(
    String id, {
    required String name,
    required String emoji,
    required int color,
  }) => _update(
    id,
    (h) => h.copyWith(name: name.trim(), emoji: emoji, color: color),
  );

  /// Deletes a habit together with its history.
  Future<void> delete(String id) async {
    await _repo.delete(id);
    _reload();
  }

  /// Checks or unchecks today. Always uses the real current day, even if the
  /// screen was left open since yesterday.
  Future<void> toggleToday(String id) =>
      toggleDay(id, ref.read(todayProvider.notifier).refresh());

  /// Checks [day] if it wasn't done, else unchecks it. Future days are
  /// ignored. Only the date fields of [day] are used.
  Future<void> toggleDay(String id, DateTime day) async {
    final today = ref.read(todayProvider.notifier).refresh();
    if (AppDates.daysFrom(today, day) > 0) return;
    final d = AppDates.dayOf(day);
    await _update(
      id,
      (h) => h.copyWith(
        doneDays: h.isDoneOn(d)
            ? h.doneDays.where((done) => done != d)
            : [...h.doneDays, d],
      ),
    );
  }

  /// Saves [change] applied to the stored habit and bumps `updatedAt`.
  /// Reads from the box, not [state]: two quick taps must both count, and
  /// [state] only catches up after the first write finished.
  Future<void> _update(String id, Habit Function(Habit) change) async {
    final habit = _repo.getById(id);
    if (habit == null) return;
    await _repo.upsert(change(habit).copyWith(updatedAt: _now()));
    _reload();
  }
}
