import 'package:flutter/material.dart';
import 'package:flutter_application_3_11/core/theme/app_colors.dart';
import 'package:flutter_application_3_11/data/db/hive_setup.dart';
import 'package:flutter_application_3_11/data/models/app_settings.dart';
import 'package:flutter_application_3_11/providers/settings_provider.dart';
import 'package:flutter_application_3_11/providers/tasks_provider.dart';
import 'package:flutter_application_3_11/ui/settings/manage_categories_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_hive.dart';

void main() {
  late HiveBoxes boxes;
  setUp(() async => boxes = await openMemoryHive());
  tearDown(() => closeMemoryHive(boxes));

  Future<ProviderContainer> pumpScreen(WidgetTester tester) async {
    final container = await tester.pumpApp(
      const ManageCategoriesScreen(),
      boxes: boxes,
    );
    await container
        .read(tasksProvider.notifier)
        .add(title: 'A', category: 'Work');
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('lists the default categories with task counts', (tester) async {
    await pumpScreen(tester);
    for (final c in AppSettings.defaultCategories) {
      expect(find.text(c), findsOneWidget, reason: c);
    }
    expect(find.text('1 task'), findsOneWidget);
  });

  testWidgets('deleting a used category asks where its tasks go', (
    tester,
  ) async {
    final container = await pumpScreen(tester);

    await tester.tap(find.byTooltip('Delete Work'));
    await tester.pumpAndSettle();
    expect(find.text('Move its 1 task to:'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SimpleDialog),
        matching: find.text('Work'),
      ),
      findsNothing,
    ); // can't move into the category being deleted

    await tester.tap(
      find.descendant(
        of: find.byType(SimpleDialog),
        matching: find.text('Study'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      container.read(settingsProvider).categories,
      isNot(contains('Work')),
    );
    expect(container.read(tasksProvider).single.category, 'Study');
  });

  testWidgets('cancelling the move dialog deletes nothing', (tester) async {
    final container = await pumpScreen(tester);
    await tester.tap(find.byTooltip('Delete Work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).categories, contains('Work'));
    expect(container.read(tasksProvider).single.category, 'Work');
  });

  testWidgets('an unused category is deleted after a plain confirm', (
    tester,
  ) async {
    final container = await pumpScreen(tester);
    await tester.tap(find.byTooltip('Delete Chores'));
    await tester.pumpAndSettle();
    expect(find.text('No task uses it.'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(
      container.read(settingsProvider).categories,
      isNot(contains('Chores')),
    );
  });

  testWidgets('the last category cannot be deleted', (tester) async {
    final container = await pumpScreen(tester);
    await container
        .read(settingsProvider.notifier)
        .replace(AppSettings(categories: ['Work']));
    await tester.pumpAndSettle();

    final button = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.delete_outline),
    );
    expect(button.onPressed, isNull);
    expect(find.byTooltip('Keep at least one category'), findsOneWidget);
  });

  testWidgets('picking a category color saves it', (tester) async {
    final container = await pumpScreen(tester);
    await tester.tap(find.byTooltip('Change color of Work'));
    await tester.pumpAndSettle();
    final hex = AppColors.labelPalette[3]
        .toARGB32()
        .toRadixString(16)
        .substring(2);
    await tester.tap(find.bySemanticsLabel(RegExp('Color $hex')));
    await tester.pumpAndSettle();

    expect(
      container.read(tagColorsProvider).forCategory('Work'),
      AppColors.labelPalette[3],
    );
  });
}
