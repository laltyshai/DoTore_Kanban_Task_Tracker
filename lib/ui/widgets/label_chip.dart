import 'package:flutter/material.dart';

import '../../core/theme/label_colors.dart';
import 'tag_colors_scope.dart';

/// Label pill in the same style as the status chip: border in the label's
/// color (picked in Settings, else fixed per label name), fill the same color
/// at 80% opacity, readable text.
class LabelChip extends StatelessWidget {
  const LabelChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final color = TagColorsScope.of(context).forLabel(label);
    return Semantics(
      label: 'Label $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: LabelColors.onColor(color),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
