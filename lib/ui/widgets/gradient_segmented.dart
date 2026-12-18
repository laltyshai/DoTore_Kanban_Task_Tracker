import 'package:flutter/material.dart';

import '../../core/theme/app_gradients.dart';

/// One option of a [GradientSegmented].
class GradientSegment<T> {
  const GradientSegment({
    required this.value,
    required this.label,
    required this.icon,
    this.tooltip,
  });

  final T value;
  final String label;
  final IconData icon;
  final String? tooltip;
}

/// Row of equal-width options where the selected one is a blue→pink gradient
/// pill. Plain data in, [onChanged] out; one tap changes the choice.
class GradientSegmented<T> extends StatelessWidget {
  const GradientSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<GradientSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (i, segment) in segments.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _Segment(
              segment: segment,
              isSelected: segment.value == selected,
              onTap: () => onChanged(segment.value),
            ),
          ),
        ],
      ],
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.segment,
    required this.isSelected,
    required this.onTap,
  });

  final GradientSegment<T> segment;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = isSelected ? scheme.onPrimary : scheme.onSurface;
    final radius = BorderRadius.circular(14);
    return Semantics(
      button: true,
      selected: isSelected,
      label: segment.label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: segment.tooltip ?? segment.label,
        child: Ink(
          height: 48,
          decoration: BoxDecoration(
            gradient: isSelected ? AppGradients.brand : null,
            borderRadius: radius,
            border: Border.all(
              color: isSelected
                  ? scheme.onSurface.withValues(alpha: 0.8)
                  : scheme.outlineVariant,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(segment.icon, size: 18, color: foreground),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    segment.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
