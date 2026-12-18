import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tag_colors.dart';
import '../../providers/settings_provider.dart';
import '../../providers/tag_usage_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/tag_color_picker.dart';
import 'tag_manager_view.dart';

/// Settings → Categories: add, recolor and delete categories.
class ManageCategoriesScreen extends ConsumerWidget {
  const ManageCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final usage = ref.watch(tagUsageProvider).categories;
    final colors = ref.watch(tagColorsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final onlyOne = settings.categories.length <= 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: TagManagerView(
        items: [
          for (final category in settings.categories)
            TagRowData(
              name: category,
              taskCount: usage[TagColors.key(category)] ?? 0,
              // Unset categories show the badge's default color, not an empty ring.
              color:
                  colors.forCategory(category) ??
                  Theme.of(context).colorScheme.secondaryContainer,
              deleteBlockedReason: onlyOne
                  ? 'Keep at least one category'
                  : null,
            ),
        ],
        addHint: 'Add a category',
        addTooltip: 'Add category',
        emptyTitle: 'No categories',
        emptyMessage: 'Add one above.',
        onAdd: notifier.addCategory,
        onPickColor: (name) => showTagColorPicker(
          context,
          title: 'Color for "$name"',
          selected: colors.forCategory(name),
          onPicked: (color) => notifier.setCategoryColor(name, color),
        ),
        onDelete: (name) async {
          final others = [
            for (final c in settings.categories)
              if (TagColors.key(c) != TagColors.key(name)) c,
          ];
          final count = usage[TagColors.key(name)] ?? 0;
          final String? moveTo;
          if (count == 0) {
            final ok = await showConfirmDialog(
              context,
              title: 'Delete category "$name"?',
              message: 'No task uses it.',
              confirmLabel: 'Delete',
              destructive: true,
            );
            moveTo = ok ? others.first : null;
          } else {
            moveTo = await showMoveTasksDialog(
              context,
              name: name,
              taskCount: count,
              targets: others,
            );
          }
          if (moveTo != null) {
            await notifier.deleteCategory(name, moveTo: moveTo);
          }
        },
      ),
    );
  }
}

/// Asks where the [taskCount] tasks of category [name] should go. Resolves to
/// the chosen category in [targets], or `null` when cancelled.
Future<String?> showMoveTasksDialog(
  BuildContext context, {
  required String name,
  required int taskCount,
  required List<String> targets,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text('Delete category "$name"?'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
          child: Text(
            'Move its $taskCount ${taskCount == 1 ? 'task' : 'tasks'} to:',
          ),
        ),
        for (final target in targets)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, target),
            child: Text(target),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ),
        ),
      ],
    ),
  );
}
