import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'providers/settings_provider.dart';
import 'ui/shell/home_shell.dart';
import 'ui/widgets/tag_colors_scope.dart';

class TaskTrackerApp extends ConsumerWidget {
  const TaskTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Saved choice from Settings → Theme (System by default).
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    final tagColors = ref.watch(tagColorsProvider);
    return MaterialApp(
      title: 'Task Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      // Above the Navigator so every route, dialog and sheet sees the colors.
      builder: (context, child) =>
          TagColorsScope(colors: tagColors, child: child!),
      home: const HomeShell(),
    );
  }
}
