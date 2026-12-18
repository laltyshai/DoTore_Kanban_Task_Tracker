import 'package:flutter/material.dart';

/// Brand palette from the StudioFlow design: pastel blue + pastel pink on a
/// cool off-white, with crisp near-black ink.
abstract final class AppColors {
  // Pastel pink: soft fill / strong (mid) fill.
  static const pink = Color(0xFFFCE7F3);
  static const pinkStrong = Color(0xFFFBCFE8);

  // Pastel blue: soft fill / strong (mid) fill.
  static const blue = Color(0xFFE0F2FE);
  static const blueStrong = Color(0xFFBAE6FD);

  // "Done" fill (emerald-100).
  static const mint = Color(0xFFD1FAE5);

  // Backgrounds.
  static const offWhite = Color(0xFFF4F8FB);
  static const darkBackground = Color(0xFF0B1120);
  static const darkSurface = Color(0xFF0F172A);

  // Text & borders.
  static const charcoal = Color(0xFF0B0F19);
  static const white = Color(0xFFFFFFFF);
  static const mutedText = Color(0xFF334155);
  static const border = Color(0xFFCBD5E1);
  static const darkBorder = Color(0xFF1E293B);

  // Alert / overdue text.
  static const alert = Color(0xFFE11D48);

  // Priority icon tints.
  static const priorityHigh = Color(0xFFE11D48);
  static const priorityMedium = Color(0xFF0369A1);
  static const priorityLow = Color(0xFF475569);

  // Label colors (GitHub-style). A label always gets the same one, picked
  // from its name by [LabelColors.of].
  static const labelPalette = [
    Color(0xFFD73A4A), // red
    Color(0xFF0075CA), // blue
    Color(0xFFA2EEEF), // cyan
    Color(0xFF7057FF), // purple
    Color(0xFF008672), // teal
    Color(0xFFE4E669), // yellow
    Color(0xFFD876E3), // pink
    Color(0xFFFBCA04), // amber
    Color(0xFF0E8A16), // green
    Color(0xFF1D76DB), // azure
    Color(0xFFB60205), // dark red
    Color(0xFF5319E7), // violet
    Color(0xFFF9D0C4), // peach
    Color(0xFFC2E0C6), // mint
    Color(0xFFBFDADC), // slate
    Color(0xFFFEF2C0), // cream
  ];
}
