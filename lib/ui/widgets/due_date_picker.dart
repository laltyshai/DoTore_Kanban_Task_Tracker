import 'package:flutter/material.dart';

import '../../core/utils/date_utils.dart';
import '../../providers/calendar_provider.dart';
import 'task_calendar.dart';
import 'gradient_button.dart';

/// Opens the app's own date picker (the same calendar as the Calendar tab).
/// Returns the chosen day at local midnight, or null if cancelled.
Future<DateTime?> showDueDatePicker(
  BuildContext context, {
  required DateTime initialDate,
  required DateTime today,
}) => showDialog<DateTime>(
  context: context,
  builder: (_) => _DueDatePickerDialog(initialDate: initialDate, today: today),
);

class _DueDatePickerDialog extends StatefulWidget {
  const _DueDatePickerDialog({required this.initialDate, required this.today});

  final DateTime initialDate;
  final DateTime today;

  @override
  State<_DueDatePickerDialog> createState() => _DueDatePickerDialogState();
}

/// Stateful only for the highlighted day and visible month while choosing;
/// nothing is saved until "Select" is pressed.
class _DueDatePickerDialogState extends State<_DueDatePickerDialog> {
  late DateTime _selected = AppDates.dayOf(widget.initialDate);
  late DateTime _focused = _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Semantics(
                header: true,
                child: Text(
                  'Due date',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TaskCalendar(
              selectedDay: _selected,
              focusedDay: _focused,
              today: widget.today,
              span: CalendarSpan.month,
              taskCountOf: (_) => 0,
              onDaySelected: (day) => setState(() {
                _selected = AppDates.dayOf(day);
                _focused = _selected;
              }),
              onPageChanged: (day) => _focused = day,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                GradientButton(
                  label: 'Select',
                  onPressed: () => Navigator.pop(context, _selected),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
