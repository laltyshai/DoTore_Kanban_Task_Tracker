import 'package:flutter_application_3_11/core/utils/date_utils.dart';
import 'package:flutter_application_3_11/core/utils/streaks.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every day from [from] to [to], both included.
Set<DateTime> range(DateTime from, DateTime to) => {
  for (var d = from; !d.isAfter(to); d = AppDates.addDays(d, 1)) d,
};

void main() {
  // Friday, with a time of day: callers may pass "now" as it is.
  final today = DateTime(2026, 12, 25, 22, 23);

  group('current', () {
    test('is 0 without done days', () {
      expect(Streaks.current({}, today), 0);
    });

    test('counts back from today', () {
      final days = range(DateTime(2026, 12, 23), DateTime(2026, 12, 25));
      expect(Streaks.current(days, today), 3);
    });

    test('keeps the run ending yesterday while today is not done', () {
      final days = range(DateTime(2026, 12, 23), DateTime(2026, 12, 24));
      expect(Streaks.current(days, today), 2);
    });

    test('is lost after a full missed day', () {
      final days = range(DateTime(2026, 12, 1), DateTime(2026, 12, 23));
      expect(Streaks.current(days, today), 0);
    });

    test('stops at the last gap (29 days since a miss on Nov 26)', () {
      final days = range(DateTime(2026, 8, 3), DateTime(2026, 12, 25))
        ..remove(DateTime(2026, 11, 26));
      expect(Streaks.current(days, today), 29);
    });

    test('runs across a year change and a leap day', () {
      expect(
        Streaks.current(
          range(DateTime(2027, 12, 30), DateTime(2028, 3, 1)),
          DateTime(2028, 3, 1),
        ),
        2 + 31 + 29 + 1,
      );
    });
  });

  group('best', () {
    test('is 0 without done days and 1 for separate days', () {
      expect(Streaks.best({}), 0);
      expect(Streaks.best({DateTime(2026, 12, 1), DateTime(2026, 12, 3)}), 1);
    });

    test('finds the longest run, whatever the order', () {
      final days = {
        DateTime(2026, 12, 25),
        ...range(DateTime(2026, 10, 30), DateTime(2026, 11, 2)),
        ...range(DateTime(2026, 9, 1), DateTime(2026, 9, 2)),
      };
      expect(Streaks.best(days), 4);
    });

    test('counts a whole year without losing a day', () {
      final days = range(DateTime(2026), DateTime(2026, 12, 31));
      expect(Streaks.best(days), 365);
    });
  });

  group('completionRate', () {
    test('uses the last 30 days, ignoring older ones', () {
      final days = {
        ...range(DateTime(2026, 12, 11), DateTime(2026, 12, 25)), // 15 days
        DateTime(2026, 11, 25), // 31st day back: outside the window
      };
      expect(
        Streaks.completionRate(days, today: today, createdAt: DateTime(2026)),
        0.5,
      );
    });

    test('a new habit counts from the day it was created', () {
      expect(
        Streaks.completionRate(
          {DateTime(2026, 12, 25)},
          today: today,
          createdAt: DateTime(2026, 12, 22, 18),
        ),
        0.25,
      );
    });

    test('days filled in before creation extend the period', () {
      expect(
        Streaks.completionRate(
          {DateTime(2026, 12, 16)},
          today: today,
          createdAt: today,
        ),
        0.1,
      );
    });

    test('is 0 when nothing is done or the clock was set back', () {
      expect(Streaks.completionRate({}, today: today, createdAt: today), 0);
      expect(
        Streaks.completionRate({}, today: today, createdAt: DateTime(2027)),
        0,
      );
    });
  });

  test('byMonth lists every month, oldest first, across a year change', () {
    final result = Streaks.byMonth(
      {
        DateTime(2026, 11, 30),
        DateTime(2027, 1, 1),
        DateTime(2027, 1, 2),
        DateTime(2026, 9, 30), // too old
      },
      today: DateTime(2027, 1, 31),
      months: 4,
    );
    expect(result, [
      (month: DateTime(2026, 10), count: 0),
      (month: DateTime(2026, 11), count: 1),
      (month: DateTime(2026, 12), count: 0),
      (month: DateTime(2027, 1), count: 2),
    ]);
  });
}
