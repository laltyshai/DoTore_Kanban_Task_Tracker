import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Gradients used by the design.
abstract final class AppGradients {
  /// Pastel blue → pastel pink, used on primary buttons.
  static const brand = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [AppColors.blueStrong, AppColors.pinkStrong],
  );

  /// Brand gradient clipped to a rounded outline, with the border drawn by the
  /// same shape. Using one shape for fill and border keeps the gradient from
  /// leaking past anti-aliased corners.
  static ShapeDecoration surface({
    required Color outline,
    required double radius,
    double outlineWidth = 1.5,
  }) => ShapeDecoration(
    gradient: brand,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: outline, width: outlineWidth),
    ),
  );
}
