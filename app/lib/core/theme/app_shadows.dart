import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Shadows (DESIGN.md §2.3): borders first; shadows only on cards, the action
/// card over the blue header, toasts and dialogs.
abstract final class AppShadows {
  /// `0 2 8 rgba(primary, .05)`.
  static List<BoxShadow> card(AppColors c) => [
    BoxShadow(
      color: c.shadow.withValues(alpha: 0.05),
      offset: const Offset(0, 2),
      blurRadius: 8,
    ),
  ];

  /// `0 14 30 rgba(primary, .10)`, for the card overlapping the header.
  static List<BoxShadow> overlay(AppColors c) => [
    BoxShadow(
      color: c.shadow.withValues(alpha: 0.10),
      offset: const Offset(0, 14),
      blurRadius: 30,
    ),
  ];

  /// Toasts and dialogs.
  static List<BoxShadow> floating(AppColors c) => [
    BoxShadow(
      color: c.shadow.withValues(alpha: 0.16),
      offset: const Offset(0, 10),
      blurRadius: 28,
    ),
  ];
}
