import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tag_colors.dart';
import '../../providers/settings_provider.dart';
import '../../providers/tag_usage_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/tag_color_picker.dart';
import 'tag_manager_view.dart';

/// Settings → Labels: add, recolor and delete labels.
class ManageLabelsScreen extends ConsumerWidget {
  const ManageLabelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final usage = ref.watch(tagUsageProvider).labels;
    final colors = ref.watch(tagColorsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Labels')),
      body: TagManagerView(
        asLabelChips: true,
        items: [
          for (final label in settings.labels)
            TagRowData(
              name: label,
              taskCount: usage[TagColors.key(label)] ?? 0,
              color: colors.forLabel(label),
            ),
        ],
        addHint: 'Add a label',
        addTooltip: 'Add label',
        emptyTitle: 'No labels yet',
        emptyMessage: 'Add one above, or while editing a task.',
        onAdd: notifier.addLabel,
        onPickColor: (name) => showTagColorPicker(
          context,
          title: 'Color for "$name"',
          selected: colors.forLabel(name),
          onPicked: (color) => notifier.setLabelColor(name, color),
        ),
        onDelete: (name) async {
          final count = usage[TagColors.key(name)] ?? 0;
          final confirmed = await showConfirmDialog(
            context,
            title: 'Delete label "$name"?',
            message: count == 0
                ? 'No task uses it.'
                : 'It will be removed from $count ${count == 1 ? 'task' : 'tasks'}.',
            confirmLabel: 'Delete',
            destructive: true,
          );
          if (confirmed) await notifier.deleteLabel(name);
        },
      ),
    );
  }
}
