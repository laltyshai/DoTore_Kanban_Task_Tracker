import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/tag_colors.dart';
import 'tasks_provider.dart';

/// How many tasks use each category and label, keyed by [TagColors.key].
final tagUsageProvider =
    Provider<({Map<String, int> categories, Map<String, int> labels})>((ref) {
      final tasks = ref.watch(tasksProvider);
      final categories = <String, int>{};
      final labels = <String, int>{};
      for (final t in tasks) {
        categories.update(
          TagColors.key(t.category),
          (n) => n + 1,
          ifAbsent: () => 1,
        );
        // A label repeated on one task still counts the task once.
        for (final l in {for (final l in t.labels) TagColors.key(l)}) {
          labels.update(l, (n) => n + 1, ifAbsent: () => 1);
        }
      }
      return (categories: categories, labels: labels);
    });
