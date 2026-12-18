import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/label_colors.dart';

/// Bottom sheet with the color palette plus a "Default color" choice.
/// Calls [onPicked] with the chosen color (`null` = default) and closes.
Future<void> showTagColorPicker(
  BuildContext context, {
  required String title,
  required Color? selected,
  required ValueChanged<Color?> onPicked,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => TagColorPicker(
      title: title,
      selected: selected,
      onPicked: (color) {
        Navigator.pop(sheetContext);
        onPicked(color);
      },
    ),
  );
}

/// The palette grid itself: stateless, so it also works outside a sheet.
class TagColorPicker extends StatelessWidget {
  const TagColorPicker({
    super.key,
    required this.title,
    required this.selected,
    required this.onPicked,
  });

  final String title;

  /// Currently picked color, or `null` when the default is in use.
  final Color? selected;
  final ValueChanged<Color?> onPicked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final color in AppColors.labelPalette)
                  _Swatch(
                    color: color,
                    isSelected: color == selected,
                    onTap: () => onPicked(color),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              // The theme's pastel button color is too faint on white.
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.onSurface,
              ),
              icon: const Icon(Icons.format_color_reset_outlined),
              label: const Text('Default color'),
              onPressed: () => onPicked(null),
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Color ${color.toARGB32().toRadixString(16).substring(2)}',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: isSelected
              ? Icon(Icons.check, color: LabelColors.onColor(color))
              : null,
        ),
      ),
    );
  }
}
