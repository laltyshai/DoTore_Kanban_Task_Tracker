import 'package:flutter/painting.dart';
import 'package:flutter_application_3_11/data/models/app_settings.dart';
import 'package:flutter_application_3_11/providers/board_provider.dart';
import 'package:flutter_application_3_11/providers/repository_providers.dart';
import 'package:flutter_application_3_11/providers/settings_provider.dart';
import 'package:flutter_application_3_11/providers/tag_usage_provider.dart';
import 'package:flutter_application_3_11/providers/tasks_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_hive.dart';

void main() {
  late TestHive hive;
  late ProviderContainer container;
  final now = DateTime(2026, 11, 5, 9);
  const red = Color(0xFFD73A4A);

  setUp(() async {
    hive = await TestHive.open();
    container = ProviderContainer(
      overrides: [
        hiveBoxesProvider.overrideWithValue(hive.boxes),
        clockProvider.overrideWithValue(() => now),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await hive.dispose();
  });

  SettingsNotifier settings() => container.read(settingsProvider.notifier);
  TasksNotifier tasks() => container.read(tasksProvider.notifier);

  test('colors are saved, reloaded and can be reset to default', () async {
    await settings().setLabelColor('Urgent', red);
    await settings().setCategoryColor('Work', red);

    final tagColors = container.read(tagColorsProvider);
    expect(tagColors.forLabel('urgent'), red);
    expect(tagColors.forCategory('work'), red);

    // Survives a restart: a fresh load reads the same maps.
    final reloaded = container.read(settingsRepositoryProvider).load();
    expect(reloaded.labelColors, {'urgent': red.toARGB32()});
    expect(reloaded.categoryColors, {'work': red.toARGB32()});

    await settings().setLabelColor('URGENT', null);
    expect(container.read(settingsProvider).labelColors, isEmpty);
  });

  test('old settings JSON without colors still loads', () {
    final s = AppSettings.fromJson({
      'labels': ['a'],
    });
    expect(s.labelColors, isEmpty);
    expect(s.categoryColors, isEmpty);
  });

  test(
    'deleteLabel removes it from settings, its color and every task',
    () async {
      await settings().addLabel('urgent');
      await settings().addLabel('home');
      await settings().setLabelColor('urgent', red);
      final a = await tasks().add(title: 'A', labels: ['urgent', 'home']);
      final b = await tasks().add(title: 'B', labels: ['Urgent']);
      final c = await tasks().add(title: 'C', labels: ['home']);

      expect(container.read(tagUsageProvider).labels['urgent'], 2);

      await settings().deleteLabel('urgent');

      final s = container.read(settingsProvider);
      expect(s.labels, ['home']);
      expect(s.labelColors, isEmpty);
      expect(tasks().byId(a.id)!.labels, ['home']);
      expect(tasks().byId(b.id)!.labels, isEmpty);
      expect(tasks().byId(c.id), c); // untouched, updatedAt not bumped
    },
  );

  test('deleteCategory moves its tasks to the chosen category', () async {
    final a = await tasks().add(title: 'A', category: 'Work');
    final b = await tasks().add(title: 'B', category: 'Chores');
    await settings().setCategoryColor('Work', red);

    await settings().deleteCategory('Work', moveTo: 'Study');

    final s = container.read(settingsProvider);
    expect(s.categories, ['Chores', 'Personal', 'Study']);
    expect(s.categoryColors, isEmpty);
    expect(tasks().byId(a.id)!.category, 'Study');
    expect(tasks().byId(b.id)!.category, 'Chores');
  });

  test('deleteCategory refuses a bad target or the last category', () async {
    final a = await tasks().add(title: 'A', category: 'Work');

    await settings().deleteCategory('Work', moveTo: 'Nope');
    await settings().deleteCategory('Work', moveTo: 'Work');
    expect(container.read(settingsProvider).categories, contains('Work'));
    expect(tasks().byId(a.id)!.category, 'Work');

    await settings().replace(AppSettings(categories: ['Work']));
    await settings().deleteCategory('Work', moveTo: 'Work');
    expect(container.read(settingsProvider).categories, ['Work']);
  });

  test('deleting a label/category clears it from the board filter', () async {
    await settings().addLabel('urgent');
    container.read(boardFilterProvider.notifier)
      ..toggleLabel('urgent')
      ..toggleCategory('Work');
    expect(container.read(boardFilterProvider).hasFilters, isTrue);

    await settings().deleteLabel('urgent');
    await settings().deleteCategory('Work', moveTo: 'Study');

    final filter = container.read(boardFilterProvider);
    expect(filter.labels, isEmpty);
    expect(filter.categories, isEmpty);
  });
}
