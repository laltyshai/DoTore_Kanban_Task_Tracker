import 'package:flutter_application_3_11/core/utils/habit_grid.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final friday = DateTime(2026, 12, 25, 22, 23);

  test('columns are weeks from Monday to Sunday, newest last', () {
    final grid = HabitGrid.build(today: friday, weeks: 3);

    expect(grid.weeks, hasLength(3));
    expect(grid.weeks.every((w) => w.length == 7), isTrue);
    expect(grid.weeks.first.first, DateTime(2026, 12, 7));
    expect(grid.weeks.first.last, DateTime(2026, 12, 13));
    expect(grid.weeks.last.first, DateTime(2026, 12, 21));
  });

  test('days after today are blank', () {
    final week = HabitGrid.build(today: friday, weeks: 1).weeks.single;

    expect(week[4], DateTime(2026, 12, 25));
    expect(week.sublist(5), [null, null]);
  });

  test('the last week is full on Sunday and has one day on Monday', () {
    final sunday = HabitGrid.build(today: DateTime(2026, 12, 27), weeks: 1);
    final monday = HabitGrid.build(today: DateTime(2026, 12, 28), weeks: 1);

    expect(sunday.weeks.single.last, DateTime(2026, 12, 27));
    expect(monday.weeks.single.nonNulls, [DateTime(2026, 12, 28)]);
  });

  test('a week belongs to the month of its Monday', () {
    // Mondays: Nov 2, 9, 16, 23, 30 and Dec 7, 14, 21.
    final grid = HabitGrid.build(today: friday, weeks: 8);

    expect(grid.months, [
      (month: DateTime(2026, 11), firstColumn: 0, columnCount: 5),
      (month: DateTime(2026, 12), firstColumn: 5, columnCount: 3),
    ]);
  });

  test('month spans cover every column once over a long range', () {
    final grid = HabitGrid.build(today: friday, weeks: 60);

    var next = 0;
    for (final span in grid.months) {
      expect(span.firstColumn, next);
      next += span.columnCount;
    }
    expect(next, 60);
    // December of both years stays separate.
    expect(grid.months.where((s) => s.month.month == 12), hasLength(2));
  });
}
