import 'package:flutter_application_3_11/core/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 5, 23, 59);

  test('daysFrom ignores the time of day', () {
    expect(AppDates.daysFrom(now, DateTime(2026, 11, 6, 0, 1)), 1);
    expect(AppDates.daysFrom(now, DateTime(2026, 11, 5, 0, 0)), 0);
    expect(AppDates.daysFrom(now, DateTime(2026, 11, 4, 23, 59)), -1);
  });

  // Only fails on a device whose clocks change, but costs nothing elsewhere.
  test('daysFrom and addDays agree on every day of two years', () {
    final start = DateTime(2026);
    for (var i = 0; i < 730; i++) {
      final day = AppDates.addDays(start, i);
      expect(AppDates.daysFrom(start, day), i);
      expect(AppDates.daysFrom(day, AppDates.addDays(day, 1)), 1);
    }
  });

  test('addDays crosses months and drops the time of day', () {
    expect(AppDates.addDays(now, -5), DateTime(2026, 10, 31));
    expect(
      AppDates.addDays(DateTime(2028, 2, 28, 12), 1),
      DateTime(2028, 2, 29),
    );
  });

  test('mondayOf', () {
    expect(AppDates.mondayOf(now), DateTime(2026, 11, 2));
    expect(AppDates.mondayOf(DateTime(2026, 11, 2)), DateTime(2026, 11, 2));
    expect(AppDates.mondayOf(DateTime(2026, 11, 1)), DateTime(2026, 10, 26));
  });

  test('dayKey round-trips and pads', () {
    expect(AppDates.dayKey(DateTime(2026, 1, 5, 23)), '2026-01-05');
    expect(AppDates.parseDayKey('2026-01-05'), DateTime(2026, 1, 5));
  });

  test('parseDayKey rejects anything that is not a real day', () {
    for (final bad in ['', '2026-1-5', '2026-02-30', '2026-01-05T00:00', 'x']) {
      expect(
        () => AppDates.parseDayKey(bad),
        throwsFormatException,
        reason: bad,
      );
    }
  });

  test('isOverdue only for earlier days', () {
    expect(AppDates.isOverdue(DateTime(2026, 11, 5, 8), now), isFalse);
    expect(AppDates.isOverdue(DateTime(2026, 11, 4), now), isTrue);
  });

  test('formatRelative', () {
    expect(AppDates.formatRelative(DateTime(2026, 11, 5), now), 'Today');
    expect(AppDates.formatRelative(DateTime(2026, 11, 6), now), 'Tomorrow');
    expect(AppDates.formatRelative(DateTime(2026, 11, 4), now), 'Yesterday');
    expect(AppDates.formatRelative(DateTime(2026, 11, 20), now), 'Nov 20');
    expect(AppDates.formatRelative(DateTime(2027, 1, 2), now), 'Jan 2, 2027');
  });

  test('isSameDay and dayOf', () {
    expect(AppDates.isSameDay(DateTime(2026, 11, 5, 1), now), isTrue);
    expect(AppDates.dayOf(now), DateTime(2026, 11, 5));
  });

  test('localDayOf uses the device time zone for UTC moments', () {
    final utc = DateTime.utc(2026, 11, 5, 23, 30);
    final local = utc.toLocal();
    expect(
      AppDates.localDayOf(utc),
      DateTime(local.year, local.month, local.day),
    );
    expect(AppDates.localDayOf(now), DateTime(2026, 11, 5));
  });

  test('formatLongDay', () {
    expect(
      AppDates.formatLongDay(DateTime(2026, 11, 5), now),
      'Thursday, Nov 5',
    );
    expect(
      AppDates.formatLongDay(DateTime(2027, 1, 2), now),
      'Saturday, Jan 2, 2027',
    );
  });
}
