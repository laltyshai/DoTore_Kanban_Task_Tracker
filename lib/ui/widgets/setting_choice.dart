import 'package:flutter/material.dart';

import 'gradient_segmented.dart';

/// One choice in a [SettingChoice].
class SettingOption<T> {
  const SettingOption(this.value, this.label, this.icon, {this.description});

  final T value;
  final String label;
  final IconData icon;

  /// Shown under the buttons while this option is selected.
  final String? description;
}

/// A setting whose options are all visible at once: a titled card with one
/// segment per option (the selected one has the gradient). One tap changes the setting; no dialog.
class SettingChoice<T> extends StatelessWidget {
  const SettingChoice({
    super.key,
    required this.icon,
    required this.title,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final List<SettingOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = options.firstWhere((o) => o.value == selected);
    final description = current.description;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Row(
                children: [
                  Icon(icon, color: theme.colorScheme.onSurface),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GradientSegmented<T>(
              segments: [
                for (final o in options)
                  GradientSegment(
                    value: o.value,
                    label: o.label,
                    icon: o.icon,
                    tooltip: '$title: ${o.label}',
                  ),
              ],
              selected: selected,
              onChanged: onChanged,
            ),
            if (description != null) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(description, style: theme.textTheme.bodyMedium),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
