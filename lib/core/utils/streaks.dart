import 'date_utils.dart';

/// Habit statistics. Every function takes the done days as local midnights
/// ([AppDates.dayOf]) and computes from scratch, so nothing can get out of
/// date when a past day is corrected.
abstract final class Streaks {
  /// Done days in a row, ending today. While [today] isn't done yet the run
  /// ending yesterday still counts; it is lost after a full missed day.
  static int current(Set<DateTime> doneDays, DateTime today) {
    var day = AppDates.dayOf(today);
    if (!doneDays.contains(day)) day = AppDates.addDays(day, -1);
    var count = 0;
    while (doneDays.contains(day)) {
      count++;
      day = AppDates.addDays(day, -1);
    }
    return count;
  }

  /// Longest run of consecutive done days.
  static int best(Set<DateTime> doneDays) {
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in doneDays.toList()..sort()) {
      final follows = previous != null && AppDates.daysFrom(previous, day) == 1;
      run = follows ? run + 1 : 1;
      if (run > best) best = run;
      previous = day;
    }
    return best;
  }

  /// Share (0 to 1) of done days among the last [window] days, today included.
  /// A newer habit counts only from its first day: [createdAt], or the first
  /// done day when earlier days were filled in.
  static double completionRate(
    Set<DateTime> doneDays, {
    required DateTime today,
    required DateTime createdAt,
    int window = 30,
  }) {
    assert(window > 0, 'window must be positive');
    var first = AppDates.localDayOf(createdAt);
    for (final day in doneDays) {
      if (day.isBefore(first)) first = day;
    }
    final age = AppDates.daysFrom(first, today) + 1;
    // At least 1, in case the device clock was set back before the first day.
    final length = age.clamp(1, window);
    var done = 0;
    for (var i = 0; i < length; i++) {
      if (doneDays.contains(AppDates.addDays(today, -i))) done++;
    }
    return done / length;
  }

  /// Done days in each of the last [months] calendar months, oldest first and
  /// ending with [today]'s month. Months without any are included as 0.
  static List<({DateTime month, int count})> byMonth(
    Set<DateTime> doneDays, {
    required DateTime today,
    int months = 6,
  }) {
    final counts = <DateTime, int>{};
    for (final day in doneDays) {
      final month = DateTime(day.year, day.month);
      counts[month] = (counts[month] ?? 0) + 1;
    }
    return [
      for (var i = months - 1; i >= 0; i--)
        if (DateTime(today.year, today.month - i) case final month)
          (month: month, count: counts[month] ?? 0),
    ];
  }
}
