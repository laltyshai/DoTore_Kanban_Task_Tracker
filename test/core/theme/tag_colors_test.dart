import 'package:flutter/painting.dart';
import 'package:flutter_application_3_11/core/theme/label_colors.dart';
import 'package:flutter_application_3_11/core/theme/tag_colors.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unset label uses its name-based default, unset category none', () {
    const colors = TagColors();
    expect(colors.forLabel('urgent'), LabelColors.of('urgent'));
    expect(colors.forCategory('Work'), isNull);
  });

  test('picked colors win and ignore case and spaces', () {
    const red = Color(0xFFD73A4A);
    final colors = TagColors(
      labels: {TagColors.key('Urgent'): red.toARGB32()},
      categories: {TagColors.key('Work'): red.toARGB32()},
    );
    expect(colors.forLabel(' urgent '), red);
    expect(colors.forCategory('WORK'), red);
  });

  test('equal maps are equal', () {
    expect(
      const TagColors(labels: {'a': 1}),
      const TagColors(labels: {'a': 1}),
    );
    expect(
      const TagColors(labels: {'a': 1}) == const TagColors(labels: {'a': 2}),
      isFalse,
    );
  });
}
