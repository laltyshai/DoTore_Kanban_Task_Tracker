import 'package:flutter/material.dart';
import 'package:flutter_application_3_11/core/theme/tag_colors.dart';
import 'package:flutter_application_3_11/core/theme/app_colors.dart';
import 'package:flutter_application_3_11/data/db/hive_setup.dart';
import 'package:flutter_application_3_11/providers/settings_provider.dart';
import 'package:flutter_application_3_11/providers/tasks_provider.dart';
import 'package:flutter_application_3_11/ui/settings/manage_labels_screen.dart';
import 'package:flutter_application_3_11/ui/widgets/label_chip.dart';
import 'package:flutter_application_3_11/ui/widgets/tag_colors_scope.dart';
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
      const ManageLabelsScreen(),
      boxes: boxes,
    );
    await container.read(settingsProvider.notifier).addLabel('urgent');
    await container
        .read(tasksProvider.notifier)
        .add(title: 'A', labels: ['urgent']);
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('lists labels with their task count', (tester) async {
    await pumpScreen(tester);
    expect(find.text('urgent'), findsOneWidget);
    expect(find.text('1 task'), findsOneWidget);
  });

  testWidgets('adds a label from the field', (tester) async {
    final container = await pumpScreen(tester);
    await tester.enterText(find.byType(TextField), 'home');
    await tester.tap(find.byTooltip('Add label'));
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).labels, ['urgent', 'home']);
    expect(find.text('Not used'), findsOneWidget);
  });

  testWidgets('picking a color saves it; Default color clears it', (
    tester,
  ) async {
    final container = await pumpScreen(tester);

    await tester.tap(find.byTooltip('Change color of urgent'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.bySemanticsLabel(
        RegExp(
          'Color ${AppColors.labelPalette[1].toARGB32().toRadixString(16).substring(2)}',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      container.read(tagColorsProvider).forLabel('urgent'),
      AppColors.labelPalette[1],
    );

    await tester.tap(find.byTooltip('Change color of urgent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Default color'));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).labelColors, isEmpty);
  });

  testWidgets('delete asks first, then removes it from the tasks too', (
    tester,
  ) async {
    final container = await pumpScreen(tester);

    await tester.tap(find.byTooltip('Delete urgent'));
    await tester.pumpAndSettle();
    expect(find.text('It will be removed from 1 task.'), findsOneWidget);

    // Cancel keeps everything.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(container.read(settingsProvider).labels, ['urgent']);

    await tester.tap(find.byTooltip('Delete urgent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).labels, isEmpty);
    expect(container.read(tasksProvider).single.labels, isEmpty);
    expect(find.text('No labels yet'), findsOneWidget);
  });

  testWidgets('a LabelChip uses the color from the scope', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TagColorsScope(
          colors: const TagColors(labels: {'urgent': 0xFF0075CA}),
          child: const LabelChip(label: 'Urgent'),
        ),
      ),
    );
    final pill = tester.widget<Container>(
      find.descendant(
        of: find.byType(LabelChip),
        matching: find.byType(Container),
      ),
    );
    final decoration = pill.decoration! as BoxDecoration;
    expect(decoration.color, const Color(0xFF0075CA).withValues(alpha: 0.6));
    expect((decoration.border! as Border).top.color, const Color(0xFF0075CA));
  });

  testWidgets('LabelChip can be tapped, selected and removed', (tester) async {
    var taps = 0;
    var removed = 0;
    Future<void> pump({bool selected = false, bool removable = false}) =>
        tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LabelChip(
                label: 'Urgent',
                selected: selected,
                onTap: removable ? null : () => taps++,
                onDeleted: removable ? () => removed++ : null,
              ),
            ),
          ),
        );

    await pump();
    expect(find.byIcon(Icons.check), findsNothing);
    await tester.tap(find.text('Urgent'));
    expect(taps, 1);

    await pump(selected: true);
    expect(find.byIcon(Icons.check), findsOneWidget);

    await pump(removable: true);
    await tester.tap(find.byTooltip('Remove Urgent'));
    expect(removed, 1);
  });
}
