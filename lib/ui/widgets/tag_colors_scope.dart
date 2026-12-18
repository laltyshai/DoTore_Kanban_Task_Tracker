import 'package:flutter/widgets.dart';

import '../../core/theme/tag_colors.dart';

/// Makes the user's picked category/label colors available to every chip and
/// badge below it, so they take plain data and need no provider.
/// Without a scope above them, widgets use the default colors.
class TagColorsScope extends InheritedWidget {
  const TagColorsScope({super.key, required this.colors, required super.child});

  final TagColors colors;

  static TagColors of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TagColorsScope>()?.colors ??
      const TagColors();

  @override
  bool updateShouldNotify(TagColorsScope oldWidget) =>
      colors != oldWidget.colors;
}
