import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_3_11/app.dart';
import 'package:flutter_application_3_11/core/theme/app_colors.dart';
import 'package:flutter_application_3_11/core/theme/app_theme.dart';
import 'package:flutter_application_3_11/data/db/hive_setup.dart';
import 'package:flutter_application_3_11/providers/repository_providers.dart';
import 'package:flutter_application_3_11/providers/today_provider.dart';
import 'package:flutter_application_3_11/ui/shell/home_shell.dart';

import '../helpers/test_hive.dart';

void main() {
  late HiveBoxes boxes;
  setUp(() async => boxes = await openMemoryHive());
  tearDown(() => closeMemoryHive(boxes));

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [hiveBoxesProvider.overrideWithValue(boxes)],
        child: const TaskTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('starts on the Board tab', (tester) async {
    await pumpApp(tester);

    expect(find.widgetWithText(AppBar, 'Board'), findsOneWidget);
    expect(find.text('No tasks yet'), findsOneWidget);
  });

  testWidgets('switches between the four tabs', (tester) async {
    await pumpApp(tester);

    const tabs = {
      'Calendar': 'Nothing scheduled',
      'Messy Can': 'The can is empty',
      'Settings': 'Categories',
      'Board': 'No tasks yet',
    };

    for (final MapEntry(key: label, value: emptyTitle) in tabs.entries) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, label), findsOneWidget, reason: label);
      expect(find.text(emptyTitle), findsOneWidget, reason: label);
    }
  });

  testWidgets('reopening the app on another day updates today', (tester) async {
    var now = DateTime(2026, 12, 25, 22);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hiveBoxesProvider.overrideWithValue(boxes),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const TaskTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    );
    expect(container.read(todayProvider), DateTime(2026, 12, 25));

    now = DateTime(2026, 12, 26, 8);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();

    expect(container.read(todayProvider), DateTime(2026, 12, 26));
  });

  test('touch effects are disabled in both themes', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      expect(theme.splashFactory, NoSplash.splashFactory);
      expect(theme.splashColor, Colors.transparent);
      expect(theme.highlightColor, Colors.transparent);
      expect(theme.hoverColor, Colors.transparent);
    }
  });

  test('themes use the brand font and palette', () {
    final light = AppTheme.light();
    final dark = AppTheme.dark();

    expect(light.textTheme.bodyMedium?.fontFamily, AppTheme.fontFamily);
    expect(dark.textTheme.bodyMedium?.fontFamily, AppTheme.fontFamily);
    expect(light.scaffoldBackgroundColor, AppColors.offWhite);
    expect(dark.scaffoldBackgroundColor, AppColors.darkBackground);
    expect(light.colorScheme.primary, AppColors.blueStrong);
    expect(light.colorScheme.primaryContainer, AppColors.pink);
    expect(light.colorScheme.onSurface, AppColors.charcoal);
  });
}
