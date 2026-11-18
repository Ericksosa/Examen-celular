import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

extension AppThemeContext on BuildContext {
  /// Color tokens of the current theme. Falls back to the default tokens for
  /// the theme's brightness when the app theme is not installed (e.g. a
  /// widget shown under a plain `MaterialApp` in tests).
  AppColors get colors {
    final theme = Theme.of(this);
    return theme.extension<AppColors>() ??
        (theme.brightness == Brightness.dark
            ? AppColors.dark
            : AppColors.light);
  }

  /// Text styles of the current theme.
  AppTypography get type =>
      Theme.of(this).extension<AppTypography>() ?? AppTypography.standard;
}

/// The system text size is large (above 140 %): rows that put a chip or a
/// button beside a text stack them instead, so nothing overflows
/// (PLAN 1.15, accessibility).
bool largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 14;
