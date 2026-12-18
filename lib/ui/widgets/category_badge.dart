import 'package:flutter/material.dart';

import '../../core/theme/label_colors.dart';
import 'tag_colors_scope.dart';

/// Small pill showing a task's category/theme.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // The color picked in Settings, else the theme's badge color.
    final picked = TagColorsScope.of(context).forCategory(category);
    final background = picked ?? scheme.secondaryContainer;
    final foreground = picked == null
        ? scheme.onSecondaryContainer
        : LabelColors.onColor(picked);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        category,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foreground, fontWeight: FontWeight.w800),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
