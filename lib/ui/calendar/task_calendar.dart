import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/theme/app_gradients.dart';
import '../../providers/calendar_provider.dart';

/// Week/month calendar with a dot under days that have tasks.
/// Renders [selectedDay]/[focusedDay] and forwards taps and swipes.
class TaskCalendar extends StatelessWidget {
  const TaskCalendar({
    super.key,
    required this.selectedDay,
    required this.focusedDay,
    required this.today,
    required this.span,
    required this.taskCountOf,
    required this.onDaySelected,
    required this.onPageChanged,
  });

  final DateTime selectedDay;
  final DateTime focusedDay;
  final DateTime today;
  final CalendarSpan span;

  /// Number of tasks due on a day (local midnight); drives the markers.
  final int Function(DateTime day) taskCountOf;

  /// Days come from the calendar as UTC midnight; only their date fields
  /// are meaningful (the notifier normalizes them).
  final ValueChanged<DateTime> onDaySelected;
  final ValueChanged<DateTime> onPageChanged;

  static const _formats = {
    CalendarSpan.week: CalendarFormat.week,
    CalendarSpan.month: CalendarFormat.month,
  };

  /// Calendar day fields → local midnight, matching the provider's keys.
  static DateTime _local(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final format = _formats[span]!;

    return TableCalendar<int>(
      firstDay: DateTime(today.year - 5),
      lastDay: DateTime(today.year + 5, 12, 31),
      focusedDay: focusedDay,
      currentDay: today,
      calendarFormat: format,
      availableCalendarFormats: {format: span.label},
      startingDayOfWeek: StartingDayOfWeek.monday,
      rowHeight: 44,
      selectedDayPredicate: (d) => isSameDay(d, selectedDay),
      // One marker per day is enough: the count is shown in the agenda.
      eventLoader: (d) => taskCountOf(_local(d)) > 0 ? const [1] : const [],
      onDaySelected: (selected, _) => onDaySelected(selected),
      onPageChanged: onPageChanged,
      headerStyle: HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        titleTextStyle: theme.textTheme.titleMedium!.copyWith(
          fontWeight: FontWeight.w800,
        ),
        leftChevronIcon: const _Chevron(Icons.chevron_left),
        rightChevronIcon: const _Chevron(Icons.chevron_right),
        leftChevronPadding: const EdgeInsets.all(4),
        rightChevronPadding: const EdgeInsets.all(4),
        leftChevronMargin: const EdgeInsets.symmetric(horizontal: 8),
        rightChevronMargin: const EdgeInsets.symmetric(horizontal: 8),
      ),
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: theme.textTheme.labelMedium!.copyWith(
          fontWeight: FontWeight.w800,
          color: scheme.onSurfaceVariant,
        ),
        weekendStyle: theme.textTheme.labelMedium!.copyWith(
          fontWeight: FontWeight.w800,
          color: scheme.onSurfaceVariant,
        ),
      ),
      calendarBuilders: CalendarBuilders(
        // Selected day: the blue→pink gradient pill; today: a pink outline.
        selectedBuilder: (context, day, _) =>
            _DayCell(day: day, kind: _DayKind.selected),
        todayBuilder: (context, day, _) =>
            _DayCell(day: day, kind: _DayKind.today),
      ),
      calendarStyle: CalendarStyle(
        outsideDaysVisible: false,
        cellMargin: const EdgeInsets.all(4),
        defaultTextStyle: const TextStyle(fontWeight: FontWeight.w700),
        weekendTextStyle: const TextStyle(fontWeight: FontWeight.w700),
        markerDecoration: BoxDecoration(
          color: scheme.onSurface,
          shape: BoxShape.circle,
        ),
        markerSize: 5,
      ),
    );
  }
}

enum _DayKind { selected, today }

/// One day cell in our design: rounded square, gradient when selected.
class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.kind});

  final DateTime day;
  final _DayKind kind;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selected = kind == _DayKind.selected;
    return Container(
      margin: const EdgeInsets.all(4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: selected ? AppGradients.brand : null,
        color: selected ? null : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected
              ? scheme.onSurface.withValues(alpha: 0.8)
              : scheme.outlineVariant,
        ),
      ),
      child: Text(
        '${day.day}',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          // Ink on the pastel fills in both themes.
          color: selected ? scheme.onPrimary : scheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

/// Header arrow in a small bordered rounded square.
class _Chevron extends StatelessWidget {
  const _Chevron(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Icon(icon, color: scheme.onSurface),
    );
  }
}
