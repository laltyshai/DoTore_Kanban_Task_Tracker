import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'label_colors.dart';

/// The colors the user picked for categories and labels (Settings), with the
/// default for names that have no pick: a name-based color for labels, none
/// (theme color) for categories.
@immutable
class TagColors {
  const TagColors({this.labels = const {}, this.categories = const {}});

  /// ARGB ints keyed by [key].
  final Map<String, int> labels;
  final Map<String, int> categories;

  /// Case- and space-insensitive key, so "Home" and " home" share a color.
  static String key(String name) => name.trim().toLowerCase();

  /// Picked color for [label], else its name-based default.
  Color forLabel(String label) {
    final picked = labels[key(label)];
    return picked == null ? LabelColors.of(label) : Color(picked);
  }

  /// Picked color for [category], or `null` to use the theme's badge color.
  Color? forCategory(String category) {
    final picked = categories[key(category)];
    return picked == null ? null : Color(picked);
  }

  @override
  bool operator ==(Object other) =>
      other is TagColors &&
      mapEquals(other.labels, labels) &&
      mapEquals(other.categories, categories);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(
      labels.entries.map((e) => Object.hash(e.key, e.value)),
    ),
    Object.hashAllUnordered(
      categories.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}
