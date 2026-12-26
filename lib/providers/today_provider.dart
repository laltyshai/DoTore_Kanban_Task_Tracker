import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/date_utils.dart';
import 'repository_providers.dart';

/// Today as local midnight. Time passing doesn't rebuild widgets by itself,
/// so [TodayNotifier.refresh] is called when the app comes back to the
/// foreground and whenever a habit is checked.
final todayProvider = NotifierProvider<TodayNotifier, DateTime>(
  TodayNotifier.new,
);

class TodayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => _today();

  /// Reads the clock again and returns the current day. Listeners are only
  /// told when the day actually changed.
  DateTime refresh() => state = _today();

  DateTime _today() => AppDates.dayOf(ref.read(clockProvider)());
}
