import 'package:flutter/material.dart';

import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_theme.dart';

/// Primary action button with the blue→pink gradient. Wraps a transparent
/// [FilledButton] so the gradient shows through; when [onPressed] is null it
/// is shown faded and does nothing. Pass [icon] for a leading icon.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = FilledButton.styleFrom(
      backgroundColor: Colors.transparent,
      disabledBackgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      disabledForegroundColor: scheme.onSurface,
      shadowColor: Colors.transparent,
      side: BorderSide.none,
    );
    final text = Text(label);
    return Opacity(
      opacity: onPressed == null ? 0.45 : 1,
      child: DecoratedBox(
        decoration: AppGradients.surface(
          outline: scheme.onSurface,
          radius: AppTheme.controlRadius,
        ),
        child: icon == null
            ? FilledButton(onPressed: onPressed, style: style, child: text)
            : FilledButton.icon(
                onPressed: onPressed,
                style: style,
                icon: icon,
                label: text,
              ),
      ),
    );
  }
}
