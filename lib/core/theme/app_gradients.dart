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
}
