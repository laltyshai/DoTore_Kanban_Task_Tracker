import 'dart:convert';

import 'package:flutter_application_3_11/data/models/habit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final created = DateTime(2026, 12, 1, 9, 30);

  Habit fullHabit() => Habit(
    id: 'habit-1',
    name: 'Duolingo',
    emoji: '📚',
    color: 0xFFFF8A65,
    doneDays: [DateTime(2026, 12, 25), DateTime(2026, 12, 3)],
    createdAt: created,
    updatedAt: created.add(const Duration(days: 24)),
  );

  Map<String, dynamic> jsonWith(String field, Object? value) => {
    ...fullHabit().toJson(),
    field: value,
  };

  test('JSON round-trip through text keeps every field', () {
    final habit = fullHabit();
    final decoded = jsonDecode(jsonEncode(habit)) as Map<String, dynamic>;
    expect(Habit.fromJson(decoded), habit);
  });

  test('done days are stored as sorted plain dates', () {
    expect(fullHabit().toJson()['doneDays'], ['2026-12-03', '2026-12-25']);
  });

  test('done days keep only the date, so one day counts once', () {
    final habit = fullHabit().copyWith(
      doneDays: [
        DateTime(2026, 12, 25, 8),
        DateTime(2026, 12, 25, 23, 59),
        DateTime.utc(2026, 12, 25), // how table_calendar hands out days
      ],
    );
    expect(habit.doneDays, {DateTime(2026, 12, 25)});
    expect(habit.isDoneOn(DateTime(2026, 12, 25, 12)), isTrue);
    expect(habit.isDoneOn(DateTime(2026, 12, 24)), isFalse);
  });

  test('done days cannot be changed from outside', () {
    expect(() => fullHabit().doneDays.clear(), throwsUnsupportedError);
  });

  test('== compares fields, ignoring the order of done days', () {
    final habit = fullHabit();
    final reordered = habit.copyWith(
      doneDays: habit.doneDays.toList().reversed,
    );
    expect(reordered, habit);
    expect(reordered.hashCode, habit.hashCode);
    expect(habit.copyWith(name: 'Other'), isNot(habit));
    expect(habit.copyWith(doneDays: const []), isNot(habit));
  });

  test('a missing updatedAt falls back to createdAt', () {
    expect(Habit.fromJson(jsonWith('updatedAt', null)).updatedAt, created);
  });

  test('bad fields throw FormatException', () {
    const bad = <(String, Object?)>[
      ('id', null),
      ('id', ''),
      ('name', 5),
      ('emoji', null),
      ('color', 'red'),
      ('doneDays', null),
      ('doneDays', 'x'),
      ('doneDays', [5]),
      ('doneDays', ['2026-02-30']),
      ('createdAt', null),
      ('createdAt', 'yesterday'),
      ('updatedAt', 'yesterday'),
    ];
    for (final (field, value) in bad) {
      expect(
        () => Habit.fromJson(jsonWith(field, value)),
        throwsFormatException,
        reason: '$field = $value',
      );
    }
  });
}
