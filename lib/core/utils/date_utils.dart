import 'package:intl/intl.dart';

/// Calendar-day helpers. All comparisons ignore the time of day.
abstract final class AppDates {
  /// Local midnight of [d]'s calendar fields (year/month/day as stored).
  ///
  /// Note: for a UTC timestamp (e.g. an imported `...Z` due date) call
  /// [localDayOf] instead; calendar widgets hand out UTC-midnight *days* whose
  /// fields are already the intended date, so they use [dayOf].
  static DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Local midnight of the day [moment] falls on in the device's time zone.
  static DateTime localDayOf(DateTime moment) => dayOf(moment.toLocal());

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Whole days from [now]'s day to [d]'s day (negative = in the past).
  ///
  /// Counted in UTC, where every day has 24 hours. Between local midnights a
  /// day can last 23 hours when clocks change, which `inDays` rounds to 0.
  static int daysFrom(DateTime now, DateTime d) => DateTime.utc(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  /// Local midnight [days] calendar days after [d]'s day (negative = before).
  /// Use this instead of adding a `Duration`, which drifts off midnight when
  /// clocks change.
  static DateTime addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  /// Monday of the week [d] is in.
  static DateTime mondayOf(DateTime d) =>
      addDays(d, DateTime.monday - d.weekday);

  /// Storage form of [d]'s day, e.g. "2026-12-25": no time, no time zone.
  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// Local midnight for a [dayKey]. Throws [FormatException] for anything
  /// else, including days that don't exist ("2026-02-30").
  static DateTime parseDayKey(String key) {
    final match = _dayKeyPattern.firstMatch(key);
    if (match != null) {
      final day = DateTime(
        int.parse(match[1]!),
        int.parse(match[2]!),
        int.parse(match[3]!),
      );
      // DateTime rolls Feb 30 over to Mar 2, so compare it back.
      if (dayKey(day) == key) return day;
    }
    throw FormatException('Not a day (expected yyyy-MM-dd): "$key"');
  }

  static final _dayKeyPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// True when [due] is on a day before [now]'s day.
  static bool isOverdue(DateTime due, DateTime now) => daysFrom(now, due) < 0;

  /// "Today", "Tomorrow", "Yesterday", "Nov 10", or "Nov 10, 2027" when the
  /// year differs from [now]'s.
  static String formatRelative(DateTime d, DateTime now) {
    switch (daysFrom(now, d)) {
      case 0:
        return 'Today';
      case 1:
        return 'Tomorrow';
      case -1:
        return 'Yesterday';
    }
    final pattern = d.year == now.year ? 'MMM d' : 'MMM d, y';
    return DateFormat(pattern).format(d);
  }

  /// "Thursday, Nov 5" (adds the year when it differs from [now]'s).
  static String formatLongDay(DateTime d, DateTime now) =>
      DateFormat(d.year == now.year ? 'EEEE, MMM d' : 'EEEE, MMM d, y')
          .format(d);
}
