import 'package:flutter/material.dart';
import 'package:flutter_application_3_11/core/theme/app_theme.dart';
import 'package:flutter_application_3_11/data/models/task.dart';
import 'package:flutter_application_3_11/ui/widgets/choice_chip_group.dart';
import 'package:flutter_application_3_11/core/theme/app_gradients.dart';
import 'package:flutter_application_3_11/ui/widgets/due_date_field.dart';
import 'package:flutter_application_3_11/ui/widgets/gradient_segmented.dart';
import 'package:flutter_application_3_11/ui/widgets/header_icon_button.dart';
import 'package:flutter_application_3_11/ui/widgets/priority_indicator.dart';
import 'package:flutter_application_3_11/ui/widgets/status_chip.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('StatusChip shows the status label', (tester) async {
    for (final status in TaskStatus.boardColumns) {
      await pump(tester, StatusChip(status: status));
      expect(find.text(status.label), findsOneWidget);
    }
  });

  testWidgets('HeaderIconButton calls back and is disabled when null', (
    tester,
  ) async {
    var taps = 0;
    await pump(
      tester,
      HeaderIconButton(
        icon: const Icon(Icons.add),
        tooltip: 'Add',
        onPressed: () => taps++,
      ),
    );
    await tester.tap(find.byTooltip('Add'));
    expect(taps, 1);

    await pump(
      tester,
      const HeaderIconButton(
        icon: Icon(Icons.add),
        tooltip: 'Add',
        onPressed: null,
      ),
    );
    await tester.tap(find.byTooltip('Add'));
    expect(taps, 1);
  });

  testWidgets('PriorityIndicator pill shows the priority name', (tester) async {
    await pump(
      tester,
      const PriorityIndicator(priority: TaskPriority.high, showLabel: true),
    );
    expect(find.text('High'), findsOneWidget);
  });

  testWidgets('selected choice chip keeps ink text on pastel blue', (
    tester,
  ) async {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: ChoiceChipGroup<String>(
              options: const ['a', 'b'],
              selected: 'a',
              labelOf: (o) => o,
              onSelected: (_) {},
            ),
          ),
        ),
      );
      final text = tester.widget<RichText>(
        find.descendant(
          of: find.byType(ChoiceChip).first,
          matching: find.byType(RichText),
        ),
      );
      expect(
        text.text.style?.color ?? const Color(0xFF000000),
        theme.colorScheme.onPrimary,
      );
    }
  });

  testWidgets(
    'GradientSegmented paints the gradient on the selected one only',
    (tester) async {
      String? picked;
      await pump(
        tester,
        GradientSegmented<String>(
          segments: const [
            GradientSegment(value: 'a', label: 'Alpha', icon: Icons.add),
            GradientSegment(value: 'b', label: 'Beta', icon: Icons.remove),
          ],
          selected: 'a',
          onChanged: (v) => picked = v,
        ),
      );

      int gradients() => tester
          .widgetList<Ink>(find.byType(Ink))
          .where((i) => (i.decoration as BoxDecoration).gradient != null)
          .length;
      expect(gradients(), 1);
      expect(
        tester
            .widget<Ink>(
              find.ancestor(of: find.text('Alpha'), matching: find.byType(Ink)),
            )
            .decoration,
        isA<BoxDecoration>().having(
          (d) => d.gradient,
          'gradient',
          AppGradients.brand,
        ),
      );

      await tester.tap(find.text('Beta'));
      expect(picked, 'b');
    },
  );

  testWidgets('DueDateField opens our calendar and returns the picked day', (
    tester,
  ) async {
    final now = DateTime(2026, 11, 5, 9);
    DateTime? changed;
    await pump(
      tester,
      DueDateField(dueDate: null, now: now, onChanged: (d) => changed = d),
    );
    expect(find.text('No due date'), findsOneWidget);

    await tester.tap(find.text('No due date'));
    await tester.pumpAndSettle();
    expect(find.text('Due date'), findsOneWidget);

    await tester.tap(find.text('12'));
    await tester.pump();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(changed, DateTime(2026, 11, 12));
  });
}
