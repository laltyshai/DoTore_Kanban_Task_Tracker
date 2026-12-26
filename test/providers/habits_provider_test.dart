import 'package:flutter_application_3_11/core/utils/streaks.dart';
import 'package:flutter_application_3_11/data/models/habit.dart';
import 'package:flutter_application_3_11/data/repositories/habit_repository.dart';
import 'package:flutter_application_3_11/providers/habits_provider.dart';
import 'package:flutter_application_3_11/providers/repository_providers.dart';
import 'package:flutter_application_3_11/providers/today_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_hive.dart';

void main() {
  late TestHive hive;
  late ProviderContainer container;
  late DateTime now;
  final today = DateTime(2026, 12, 25);

  setUp(() async {
    hive = await TestHive.open();
    now = DateTime(2026, 12, 25, 22, 23);
    container = ProviderContainer(
      overrides: [
        hiveBoxesProvider.overrideWithValue(hive.boxes),
        clockProvider.overrideWithValue(() => now),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await hive.dispose();
  });

  HabitsNotifier notifier() => container.read(habitsProvider.notifier);
  List<Habit> habits() => container.read(habitsProvider);
  Future<Habit> addHabit([String name = 'Duo']) =>
      notifier().add(name: name, emoji: '📚', color: 0xFFFF8A65);

  test('add stores a trimmed habit with timestamps from the clock', () async {
    final habit = await addHabit('  Duo  ');

    expect(habits(), [habit]);
    expect(habit.name, 'Duo');
    expect(habit.doneDays, isEmpty);
    expect(habit.createdAt, now);
    expect(container.read(habitRepositoryProvider).getById(habit.id), habit);
  });

  test('habits are listed oldest first', () async {
    for (final name in ['first', 'second', 'third', 'fourth']) {
      await addHabit(name);
      now = now.add(const Duration(minutes: 1));
    }
    expect(habits().map((h) => h.name), ['first', 'second', 'third', 'fourth']);
  });

  test('edit changes the look, keeps history and bumps updatedAt', () async {
    final habit = await addHabit();
    await notifier().toggleToday(habit.id);
    now = now.add(const Duration(minutes: 5));

    await notifier().edit(habit.id, name: ' Read ', emoji: '📖', color: 1);

    final edited = habits().single;
    expect((edited.name, edited.emoji, edited.color), ('Read', '📖', 1));
    expect(edited.doneDays, {today});
    expect(edited.createdAt, habit.createdAt);
    expect(edited.updatedAt, now);
  });

  test('delete removes the habit from state and storage', () async {
    final habit = await addHabit();
    await notifier().delete(habit.id);

    expect(habits(), isEmpty);
    expect(hive.boxes.habits.isEmpty, isTrue);
  });

  test('toggleToday checks, then unchecks', () async {
    final habit = await addHabit();

    await notifier().toggleToday(habit.id);
    expect(habits().single.doneDays, {today});

    await notifier().toggleToday(habit.id);
    expect(habits().single.doneDays, isEmpty);
  });

  test('two quick taps both count', () async {
    final habit = await addHabit();
    await Future.wait([
      notifier().toggleToday(habit.id),
      notifier().toggleToday(habit.id),
    ]);
    expect(habits().single.doneDays, isEmpty);
  });

  test('correcting a past day repairs the streak', () async {
    final habit = await addHabit();
    await notifier().toggleDay(habit.id, DateTime(2026, 12, 23));
    await notifier().toggleToday(habit.id);
    expect(Streaks.current(habits().single.doneDays, today), 1);

    // table_calendar hands out UTC midnights.
    await notifier().toggleDay(habit.id, DateTime.utc(2026, 12, 24));
    expect(Streaks.current(habits().single.doneDays, today), 3);
  });

  test('future days are ignored', () async {
    final habit = await addHabit();
    await notifier().toggleDay(habit.id, DateTime(2026, 12, 26));
    expect(habits(), [habit]);
  });

  test('changing a deleted habit does nothing', () async {
    final habit = await addHabit();
    await notifier().delete(habit.id);

    await notifier().toggleToday(habit.id);
    await notifier().edit(habit.id, name: 'x', emoji: 'x', color: 1);
    expect(habits(), isEmpty);
  });

  test('a check after midnight lands on the new day', () async {
    final habit = await addHabit();
    expect(container.read(todayProvider), today);

    now = DateTime(2026, 12, 26, 0, 5);
    await notifier().toggleToday(habit.id);

    expect(habits().single.doneDays, {DateTime(2026, 12, 26)});
    expect(container.read(todayProvider), DateTime(2026, 12, 26));
  });

  test('picks up writes made outside the notifier', () async {
    expect(habits(), isEmpty);
    final external = Habit.create(name: 'x', emoji: 'x', color: 1, now: now);
    await HabitRepository(hive.boxes.habits).upsert(external);
    await Future<void>.delayed(Duration.zero);

    expect(habits(), [external]);
  });

  test('todayProvider only notifies when the day changes', () {
    final seen = <DateTime>[];
    container.listen(todayProvider, (_, day) => seen.add(day));

    now = DateTime(2026, 12, 25, 23, 59);
    container.read(todayProvider.notifier).refresh();
    now = DateTime(2026, 12, 26);
    container.read(todayProvider.notifier).refresh();

    expect(seen, [DateTime(2026, 12, 26)]);
  });
}
