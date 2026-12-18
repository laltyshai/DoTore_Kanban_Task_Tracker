import 'package:flutter/material.dart';

import '../../core/utils/date_utils.dart';
import 'due_date_picker.dart';

/// Shows the due date (or "No due date"); tap to pick, ✕ to clear.
class DueDateField extends StatelessWidget {
  const DueDateField({
    super.key,
    required this.dueDate,
    required this.now,
    required this.onChanged,
  });

  final DateTime? dueDate;
  final DateTime now;
  final ValueChanged<DateTime?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final today = AppDates.dayOf(now);
    final picked = await showDueDatePicker(
      context,
      initialDate: dueDate ?? today,
      today: today,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final date = dueDate;
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: scheme.outlineVariant),
    );
    return Material(
      color: scheme.surface,
      shape: shape,
      child: ListTile(
        shape: shape,
        leading: const Icon(Icons.event_outlined),
        title: Text(
          date == null ? 'No due date' : AppDates.formatRelative(date, now),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        onTap: () => _pick(context),
        trailing: date == null
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Clear due date',
                onPressed: () => onChanged(null),
              ),
      ),
    );
  }
}
