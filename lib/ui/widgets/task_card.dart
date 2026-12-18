import 'package:flutter/material.dart';

import '../../core/utils/date_utils.dart';
import '../../data/models/task.dart';
import 'category_badge.dart';
import 'label_chip.dart';
import 'priority_indicator.dart';
import 'status_chip.dart';

/// Compact task summary: priority, title, labels, category, subtask ratio,
/// due date,
/// and (when [onDoneChanged] is given) a "done" checkbox on the right.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.now,
    this.onTap,
    this.onLongPress,
    this.onDoneChanged,
    this.showStatus = true,
  });

  final Task task;

  /// Used to show "Today"/"Overdue"; pass the app clock's time.
  final DateTime now;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Called with `true` when the checkbox is ticked, `false` when cleared.
  /// No checkbox is shown when this is null (e.g. in the random-pick dialog).
  final ValueChanged<bool>? onDoneChanged;

  /// Shows the status chip; the board hides it because the status is already
  /// the section the card sits in.
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final due = task.dueDate;
    final overdue = task.isOverdueAt(now);
    final isDone = task.status == TaskStatus.done;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            14,
            12,
            onDoneChanged == null ? 14 : 0,
            12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tag on the left, priority pill on the right.
                    Row(
                      children: [
                        Flexible(child: CategoryBadge(category: task.category)),
                        const Spacer(),
                        PriorityIndicator(
                          priority: task.priority,
                          showLabel: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (task.labels.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final label in task.labels)
                            LabelChip(label: label),
                        ],
                      ),
                    ],
                    const SizedBox(height: 10),
                    Divider(color: theme.colorScheme.outlineVariant),
                    const SizedBox(height: 6),
                    // Due date and subtasks on the left, status on the right.
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 10,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (due != null)
                                _Meta(
                                  icon: Icons.event_outlined,
                                  text: overdue
                                      ? 'Overdue · ${AppDates.formatRelative(due, now)}'
                                      : AppDates.formatRelative(due, now),
                                  color: overdue
                                      ? theme.colorScheme.error
                                      : null,
                                ),
                              if (task.subtasks.isNotEmpty)
                                _Meta(
                                  icon: Icons.checklist,
                                  text: task.subtaskRatio,
                                  semanticLabel:
                                      '${task.completedSubtasks} of '
                                      '${task.subtasks.length} subtasks done',
                                ),
                            ],
                          ),
                        ),
                        if (showStatus) ...[
                          const SizedBox(width: 8),
                          StatusChip(status: task.status),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (onDoneChanged case final onDone?)
                Checkbox(
                  value: isDone,
                  semanticLabel: isDone
                      ? 'Mark "${task.title}" as not done'
                      : 'Mark "${task.title}" as done',
                  onChanged: (v) => onDone(v ?? false),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({
    required this.icon,
    required this.text,
    this.color,
    this.semanticLabel,
  });

  final IconData icon;
  final String text;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: color,
      fontWeight: color != null ? FontWeight.w800 : FontWeight.w600,
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color ?? style?.color),
          const SizedBox(width: 4),
          Text(text, style: style),
        ],
      ),
    );
  }
}
