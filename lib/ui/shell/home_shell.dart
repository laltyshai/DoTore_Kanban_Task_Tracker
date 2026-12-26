import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/today_provider.dart';
import '../board/board_screen.dart';
import '../calendar/calendar_screen.dart';
import '../messy_can/messy_can_screen.dart';
import '../settings/settings_screen.dart';
import '../widgets/gradient_pill.dart';

/// Bottom navigation with the four main areas of the app.
/// Uses an [IndexedStack] so each tab keeps its scroll/state when switching.
/// Stateful only for the selected tab index, which is local, visual-only state,
/// and to own the listener that refreshes "today" when the app is reopened.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(todayProvider.notifier).refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  static const _screens = <Widget>[
    BoardScreen(),
    CalendarScreen(),
    MessyCanScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.view_kanban_outlined),
              selectedIcon: _SelectedTab(Icons.view_kanban),
              label: 'Board',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: _SelectedTab(Icons.calendar_month),
              label: 'Calendar',
            ),
            NavigationDestination(
              icon: Icon(Icons.lightbulb_outline),
              selectedIcon: _SelectedTab(Icons.lightbulb),
              label: 'Messy Can',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: _SelectedTab(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

/// Icon of the selected tab, drawn on the blue→pink gradient pill.
class _SelectedTab extends StatelessWidget {
  const _SelectedTab(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      GradientPill(width: 56, height: 32, borderAlpha: 0.2, child: Icon(icon));
}
