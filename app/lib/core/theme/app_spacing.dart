import 'package:flutter/animation.dart';

/// 4 px grid (DESIGN.md §2.3).
abstract final class AppSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s48 = 48;

  /// Side margin of teacher screens.
  static const double gutter = 16;

  /// Side margin in student mode.
  static const double gutterStudent = 20;
}

/// Corner radii (DESIGN.md §2.3).
abstract final class AppRadii {
  static const double field = 14;
  static const double card = 16;
  static const double banner = 12;
  static const double toast = 20;

  /// Blue header: bottom corners only.
  static const double header = 22;

  /// Pills: buttons, chips, search, tabs.
  static const double full = 999;
}

/// Sizes and stroke widths (DESIGN.md §2.3–§3).
abstract final class AppSizes {
  static const double minTouch = 48;
  static const double button = 52;
  static const double buttonStudent = 56;
  static const double field = 52;
  static const double fieldStudent = 56;
  static const double navBar = 70;
  static const double navIndicatorWidth = 18;
  static const double navIndicatorHeight = 3;
  static const double sideNavWidth = 240;
  static const double answerOptionMinHeight = 70;
  static const double pillTab = 40;
  static const double progressBar = 8;
  static const double switchWidth = 52;
  static const double switchHeight = 32;

  static const double icon = 24;
  static const double iconSmall = 20;
  static const double iconInline = 18;

  static const double statusDot = 8;
  static const double bubbleSmall = 22;
  static const double bubbleCheckbox = 26;
  static const double bubbleStep = 30;
  static const double bubbleReview = 38;
  static const double bubbleOption = 42;
  static const double bubbleLarge = 50;

  static const double borderThin = 1;
  static const double border = 1.5;
  static const double borderStrong = 2;
  static const double focusRing = 3;
  static const double focusGap = 2;

  /// The action card overlaps the blue header by this much.
  static const double headerOverlap = 46;

  /// Width breakpoints (DESIGN.md §5).
  static const double compactMax = 600;
  static const double expandedMin = 840;
  static const double mediumContentMax = 640;
  static const double expandedContentMax = 1120;
}

/// Motion (DESIGN.md §2.5). Honor `MediaQuery.disableAnimations`.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Curve curve = Curves.easeOutCubic;
}
