import 'package:flutter/material.dart' show Color, ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/tag_colors.dart';
import '../data/models/app_settings.dart';
import '../data/repositories/settings_repository.dart';
import 'repository_providers.dart';
import 'tasks_provider.dart';

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// Picked category/label colors; only changes when a color changes.
final tagColorsProvider = Provider<TagColors>((ref) {
  final s = ref.watch(settingsProvider);
  return TagColors(labels: s.labelColors, categories: s.categoryColors);
});

class SettingsNotifier extends Notifier<AppSettings> {
  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> replace(AppSettings settings) async {
    await _repo.save(settings);
    state = settings;
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      replace(state.copyWith(themeMode: mode));

  Future<void> setBoardLayout(BoardLayout layout) =>
      replace(state.copyWith(boardLayout: layout));

  /// Adds a category if it's new (case-insensitive) and non-blank.
  Future<void> addCategory(String name) async {
    final updated = _addUnique(state.categories, name);
    if (updated != null) await replace(state.copyWith(categories: updated));
  }

  /// Adds a label if it's new (case-insensitive) and non-blank.
  Future<void> addLabel(String name) async {
    final updated = _addUnique(state.labels, name);
    if (updated != null) await replace(state.copyWith(labels: updated));
  }

  /// Sets the color of [name]; `null` goes back to the default color.
  Future<void> setCategoryColor(String name, Color? color) => replace(
    state.copyWith(
      categoryColors: _withColor(state.categoryColors, name, color),
    ),
  );

  Future<void> setLabelColor(String name, Color? color) => replace(
    state.copyWith(labelColors: _withColor(state.labelColors, name, color)),
  );

  /// Deletes a label from the list and from every task that has it.
  Future<void> deleteLabel(String name) async {
    await ref.read(tasksProvider.notifier).removeLabel(name);
    await replace(
      state.copyWith(
        labels: _without(state.labels, name),
        labelColors: _withColor(state.labelColors, name, null),
      ),
    );
  }

  /// Deletes a category; its tasks move to [moveTo]. Does nothing if that
  /// would leave no category or [moveTo] is not another existing category.
  Future<void> deleteCategory(String name, {required String moveTo}) async {
    final key = TagColors.key(name);
    final target = state.categories.where(
      (c) =>
          TagColors.key(c) == TagColors.key(moveTo) && TagColors.key(c) != key,
    );
    if (target.isEmpty) return;
    await ref.read(tasksProvider.notifier).reassignCategory(name, target.first);
    await replace(
      state.copyWith(
        categories: _without(state.categories, name),
        categoryColors: _withColor(state.categoryColors, name, null),
      ),
    );
  }

  static List<String> _without(List<String> list, String name) => [
    for (final e in list)
      if (TagColors.key(e) != TagColors.key(name)) e,
  ];

  static Map<String, int> _withColor(
    Map<String, int> colors,
    String name,
    Color? color,
  ) {
    final updated = {...colors}..remove(TagColors.key(name));
    if (color != null) updated[TagColors.key(name)] = color.toARGB32();
    return updated;
  }

  static List<String>? _addUnique(List<String> list, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    final lower = trimmed.toLowerCase();
    if (list.any((e) => e.toLowerCase() == lower)) return null;
    return [...list, trimmed];
  }
}
