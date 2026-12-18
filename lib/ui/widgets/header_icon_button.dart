import 'package:flutter/material.dart';

import '../../core/theme/app_gradients.dart';

/// Square rounded action button for screen headers (filter, pick, today…):
/// blue→pink gradient with a thin ink outline. Plain data in, callback out.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final Widget icon;
  final String tooltip;

  /// Null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: enabled ? AppGradients.brand : null,
          color: enabled ? null : scheme.outlineVariant.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: scheme.onSurface.withValues(alpha: enabled ? 0.8 : 0.2),
          ),
        ),
        child: IconButton(
          tooltip: tooltip,
          icon: icon,
          onPressed: onPressed,
          style: IconButton.styleFrom(
            fixedSize: const Size(42, 42),
            foregroundColor: scheme.onPrimary,
            disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }
}
