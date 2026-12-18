import 'package:flutter/material.dart';

import '../../core/theme/label_colors.dart';
import 'tag_colors_scope.dart';

/// Label pill in the same style as the status chip: border in the label's
/// color (picked in Settings, else fixed per label name), fill the same color
/// at 60% opacity, readable text.
///
/// Plain by default. Give [onTap] to make it a button (filters, suggestions),
/// [selected] to show a check, [leading] for an icon, or [onDeleted] for a
/// small remove button.
class LabelChip extends StatelessWidget {
  const LabelChip({
    super.key,
    required this.label,
    this.onTap,
    this.onDeleted,
    this.selected = false,
    this.leading,
    this.deleteTooltip,
  });

  final String label;
  final VoidCallback? onTap;
  final VoidCallback? onDeleted;

  /// Shows a check mark before the name.
  final bool selected;

  /// Optional icon before the name (ignored while [selected]).
  final IconData? leading;

  /// Tooltip of the remove button; defaults to "Remove <label>".
  final String? deleteTooltip;

  @override
  Widget build(BuildContext context) {
    final color = TagColorsScope.of(context).forLabel(label);
    final onColor = LabelColors.onColor(color);
    final icon = selected ? Icons.check : leading;

    final pill = Container(
      padding: EdgeInsets.fromLTRB(10, 4, onDeleted == null ? 10 : 6, 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: onColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: onColor, fontWeight: FontWeight.w800),
            ),
          ),
          if (onDeleted case final onDelete?) ...[
            const SizedBox(width: 2),
            Tooltip(
              message: deleteTooltip ?? 'Remove $label',
              child: InkResponse(
                onTap: onDelete,
                radius: 14,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.close, size: 14, color: onColor),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return Semantics(
        label: 'Label $label',
        // Keep the remove button reachable for screen readers.
        excludeSemantics: onDeleted == null,
        child: pill,
      );
    }
    return Semantics(
      button: true,
      selected: selected,
      label: 'Label $label',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: pill,
      ),
    );
  }
}
