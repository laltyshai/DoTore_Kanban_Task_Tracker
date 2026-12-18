import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/task.dart';

/// Rounded pill with a task's status: white for "To Do", pastel blue for
/// "In Progress", mint for "Done".
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final TaskStatus status;

  /// One entry per status; a new status only needs a new entry here.
  static const _fills = {
    TaskStatus.todo: AppColors.white,
    TaskStatus.inProgress: AppColors.blueStrong,
    TaskStatus.done: AppColors.mint,
    TaskStatus.messyCan: AppColors.pink,
  };

  @override
  Widget build(BuildContext context) {
    final isTodo = status == TaskStatus.todo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: _fills[status],
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isTodo
              ? AppColors.border
              : AppColors.charcoal.withValues(alpha: 0.2),
        ),
      ),
      child: Text(
        status.label,
        maxLines: 1,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          // Ink on the pastel fills, in light and dark theme alike.
          color: AppColors.charcoal,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
