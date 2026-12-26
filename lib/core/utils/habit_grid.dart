import 'date_utils.dart';

/// Neighboring week columns that belong to the same month.
typedef MonthSpan = ({DateTime month, int firstColumn, int columnCount});

/// Which day goes in which square of a habit's day grid: one column per week
/// (oldest first), Monday at the top.
class HabitGrid {
  const HabitGrid._({required this.weeks, required this.months});

  /// The last [weeks] weeks, ending with the week [today] is in.
  factory HabitGrid.build({required DateTime today, required int weeks}) {
    assert(weeks > 0, 'weeks must be positive');
    final lastMonday = AppDates.mondayOf(today);
    final columns = <List<DateTime?>>[];
    final months = <MonthSpan>[];
    for (var column = 0; column < weeks; column++) {
      final monday = AppDates.addDays(lastMonday, (column - weeks + 1) * 7);
      columns.add([
        for (var i = 0; i < DateTime.daysPerWeek; i++)
          _unlessFuture(AppDates.addDays(monday, i), today),
      ]);

      // A week belongs to the month of its Monday.
      final month = DateTime(monday.year, monday.month);
      if (months.isNotEmpty && months.last.month == month) {
        final span = months.removeLast();
        months.add((
          month: month,
          firstColumn: span.firstColumn,
          columnCount: span.columnCount + 1,
        ));
      } else {
        months.add((month: month, firstColumn: column, columnCount: 1));
      }
    }
    return HabitGrid._(weeks: columns, months: months);
  }

  /// `weeks[column][row]`: a local midnight, or `null` for a future day,
  /// which stays blank. Every column has 7 rows.
  final List<List<DateTime?>> weeks;

  /// Month labels and the columns they cover, oldest first.
  final List<MonthSpan> months;

  static DateTime? _unlessFuture(DateTime day, DateTime today) =>
      AppDates.daysFrom(today, day) > 0 ? null : day;
}
