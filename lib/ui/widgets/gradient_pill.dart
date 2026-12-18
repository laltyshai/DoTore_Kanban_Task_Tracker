import 'package:flutter/material.dart';

import '../../core/theme/app_gradients.dart';

/// Rounded blue→pink gradient surface with a thin ink outline. Icons and
/// text inside it use the ink color, so they stay readable in both themes.
class GradientPill extends StatelessWidget {
  const GradientPill({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.radius = 16,
    this.borderAlpha = 0.8,
  });

  final Widget child;
  final double? width;
  final double? height;
  final double radius;

  /// Opacity of the outline (the selected tab uses a fainter one).
  final double borderAlpha;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppGradients.brand,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: scheme.onSurface.withValues(alpha: borderAlpha),
        ),
      ),
      child: SizedBox(
        width: width,
        height: height,
        child: IconTheme.merge(
          data: IconThemeData(color: scheme.onPrimary),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: scheme.onPrimary),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
