import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

extension AppThemeContext on BuildContext {
  /// Color tokens of the current theme.
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  /// Text styles of the current theme.
  AppTypography get type => Theme.of(this).extension<AppTypography>()!;
}
