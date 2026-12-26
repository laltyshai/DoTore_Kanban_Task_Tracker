import 'package:flutter_application_3_11/data/db/hive_setup.dart';
import 'package:flutter_application_3_11/data/models/habit.dart';
import 'package:flutter_application_3_11/data/repositories/habit_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../helpers/test_hive.dart';

void main() {
  late TestHive hive;
  late HabitRepository repo;
  final now = DateTime(2026, 12, 25);

  Habit habit(String name) =>
      Habit.create(name: name, emoji: '⭐', color: 0xFF00FF00, now: now);

  setUp(() async {
    hive = await TestHive.open();
    repo = HabitRepository(hive.boxes.habits);
  });
  tearDown(() => hive.dispose());

  test('upsert, getById, getAll, delete', () async {
    final a = habit('A');
    final b = habit('B');
    await repo.upsert(a);
    await repo.upsert(b);
    expect(repo.getById(a.id), a);
    expect(repo.getAll(), unorderedEquals([a, b]));

    final done = a.copyWith(doneDays: [now]);
    await repo.upsert(done);
    expect(repo.getById(a.id), done);
    expect(repo.getAll(), hasLength(2));

    await repo.delete(a.id);
    expect(repo.getById(a.id), isNull);
    expect(repo.getAll(), [b]);
  });

  test('replaceAll clears old habits', () async {
    await repo.upsertAll([habit('old 1'), habit('old 2')]);
    final fresh = habit('fresh');
    await repo.replaceAll([fresh]);
    expect(repo.getAll(), [fresh]);
  });

  test('skips corrupt entries instead of failing', () async {
    final good = habit('good');
    await repo.upsert(good);
    await hive.boxes.habits.put('broken', '{not json');
    await hive.boxes.habits.put('no-name', '{"id":"no-name"}');
    expect(repo.getAll(), [good]);
  });

  test('data survives closing and reopening the box', () async {
    final kept = habit('persist me').copyWith(doneDays: [now]);
    await repo.upsert(kept);
    await hive.boxes.habits.close();

    final reopened = await Hive.openBox<String>(HiveSetup.habitsBoxName);
    expect(HabitRepository(reopened).getById(kept.id), kept);
  });

  test('watch emits on changes', () async {
    final events = repo.watch().take(2).toList();
    await repo.upsert(habit('A'));
    await repo.clear();
    expect(await events, hasLength(2));
  });
}
