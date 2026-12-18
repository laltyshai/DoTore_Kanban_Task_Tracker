import 'package:flutter/material.dart';

import '../widgets/add_item_field.dart';
import '../widgets/empty_state.dart';

/// One row of [TagManagerView]: a category or label with its usage.
class TagRowData {
  const TagRowData({
    required this.name,
    required this.taskCount,
    required this.color,
    this.deleteBlockedReason,
  });

  final String name;
  final int taskCount;

  /// Color shown in the row's dot; `null` draws an empty ring (theme default).
  final Color? color;

  /// When set, the delete button is disabled and shows this as its tooltip.
  final String? deleteBlockedReason;
}

/// List of categories or labels with a color button and a delete button per
/// row, and an add field. Plain data in, callbacks out; the screens around it
/// talk to the providers.
class TagManagerView extends StatelessWidget {
  const TagManagerView({
    super.key,
    required this.items,
    required this.addHint,
    required this.addTooltip,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onAdd,
    required this.onPickColor,
    required this.onDelete,
  });

  final List<TagRowData> items;
  final String addHint;
  final String addTooltip;
  final String emptyTitle;
  final String emptyMessage;
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onPickColor;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        AddItemField(hintText: addHint, addTooltip: addTooltip, onAdd: onAdd),
        const SizedBox(height: 8),
        if (items.isEmpty)
          EmptyState(
            icon: Icons.label_outline,
            title: emptyTitle,
            message: emptyMessage,
          )
        else
          for (final item in items)
            _TagRow(
              item: item,
              onPickColor: () => onPickColor(item.name),
              onDelete: () => onDelete(item.name),
            ),
      ],
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({
    required this.item,
    required this.onPickColor,
    required this.onDelete,
  });

  final TagRowData item;
  final VoidCallback onPickColor;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = item.taskCount;
    return Card(
      child: ListTile(
        leading: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: item.color,
            shape: BoxShape.circle,
            border: Border.all(color: scheme.outlineVariant, width: 2),
          ),
        ),
        title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          count == 0 ? 'Not used' : '$count ${count == 1 ? 'task' : 'tasks'}',
        ),
        onTap: onPickColor,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.palette_outlined),
              tooltip: 'Change color of ${item.name}',
              onPressed: onPickColor,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: item.deleteBlockedReason ?? 'Delete ${item.name}',
              color: scheme.error,
              onPressed: item.deleteBlockedReason == null ? onDelete : null,
            ),
          ],
        ),
      ),
    );
  }
}
