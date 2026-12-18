import 'package:flutter/material.dart';

import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_theme.dart';

/// Extended floating action button with the blue→pink gradient. It wraps a
/// real [FloatingActionButton] (transparent, so the gradient shows through).
class GradientFab extends StatelessWidget {
  const GradientFab({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final Widget icon;
  final Widget label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: AppGradients.surface(
        outline: Theme.of(context).colorScheme.onSurface,
        radius: AppTheme.controlRadius,
      ),
      child: FloatingActionButton.extended(
        onPressed: onPressed,
        icon: icon,
        label: label,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}
