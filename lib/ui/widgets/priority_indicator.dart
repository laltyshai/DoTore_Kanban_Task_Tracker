import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/task.dart';

/// Icon (or, with [showLabel], a small pill with the priority name) for a
/// [TaskPriority]: flame = high, arrow = medium, dash = low.
class PriorityIndicator extends StatelessWidget {
  const PriorityIndicator({
    super.key,
    required this.priority,
    this.showLabel = false,
  });

  final TaskPriority priority;
  final bool showLabel;

  /// One entry per priority; a new priority only needs a new entry here.
  static const _styles = {
    TaskPriority.high: _Style(
      Icons.local_fire_department_rounded,
      AppColors.priorityHigh,
      AppColors.pink,
    ),
    TaskPriority.medium: _Style(
      Icons.north_east_rounded,
      AppColors.priorityMedium,
      AppColors.blue,
    ),
    TaskPriority.low: _Style(
      Icons.remove_rounded,
      AppColors.priorityLow,
      Color(0xFFF1F5F9),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final style = _styles[priority]!;
    final icon = Icon(style.icon, size: showLabel ? 14 : 20, color: style.tint);
    return Semantics(
      label: '${priority.label} priority',
      excludeSemantics: true,
      child: showLabel
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: style.fill,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.charcoal.withValues(alpha: 0.15),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon,
                  const SizedBox(width: 4),
                  Text(
                    priority.label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.charcoal,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            )
          : icon,
    );
  }
}

class _Style {
  const _Style(this.icon, this.tint, this.fill);

  final IconData icon;
  final Color tint;
  final Color fill;
}
