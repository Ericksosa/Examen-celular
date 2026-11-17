import 'package:flutter/material.dart';

/// Font families bundled in assets/fonts (OFL). Nothing is downloaded.
abstract final class AppFonts {
  /// Titles and big numbers.
  static const String display = 'Lexend';

  /// Body and UI text.
  static const String body = 'NotoSans';

  /// Fallback for math symbols missing from NotoSans (≤ ≥ √ ≠ ∞ ∑ ...).
  static const String math = 'NotoSansMath';

  static const List<String> fallback = [math];
}

/// Text styles from DESIGN.md §2.2. Colors are left unset so they inherit
/// from the surrounding `DefaultTextStyle`/theme; widgets add a color token.
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.hero,
    required this.screenTitle,
    required this.appBarTitle,
    required this.section,
    required this.number,
    required this.body,
    required this.bodyMedium,
    required this.bodySmall,
    required this.label,
    required this.caption,
    required this.navLabel,
    required this.examQuestion,
    required this.examOption,
  });

  final TextStyle hero;
  final TextStyle screenTitle;
  final TextStyle appBarTitle;
  final TextStyle section;

  /// Lexend 600 with tabular figures. Size it per use with [numberOf].
  final TextStyle number;
  final TextStyle body;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;
  final TextStyle label;
  final TextStyle caption;

  /// Bottom navigation labels (never smaller than 11).
  final TextStyle navLabel;
  final TextStyle examQuestion;
  final TextStyle examOption;

  /// [number] at one of the sizes allowed by DESIGN.md (22–60).
  TextStyle numberOf(double size) =>
      number.copyWith(fontSize: size, height: 1.1);

  static const _tabular = [FontFeature.tabularFigures()];

  static const AppTypography standard = AppTypography(
    hero: TextStyle(
      fontFamily: AppFonts.display,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 34,
      height: 38 / 34,
      fontWeight: FontWeight.w600,
    ),
    screenTitle: TextStyle(
      fontFamily: AppFonts.display,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 32,
      height: 36 / 32,
      fontWeight: FontWeight.w600,
    ),
    appBarTitle: TextStyle(
      fontFamily: AppFonts.display,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 22,
      height: 28 / 22,
      fontWeight: FontWeight.w600,
    ),
    section: TextStyle(
      fontFamily: AppFonts.display,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 19,
      height: 24 / 19,
      fontWeight: FontWeight.w600,
    ),
    number: TextStyle(
      fontFamily: AppFonts.display,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 22,
      height: 1.1,
      fontWeight: FontWeight.w600,
      fontFeatures: _tabular,
    ),
    body: TextStyle(
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w400,
    ),
    bodyMedium: TextStyle(
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w500,
    ),
    bodySmall: TextStyle(
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w400,
    ),
    label: TextStyle(
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 15,
      height: 20 / 15,
      fontWeight: FontWeight.w700,
    ),
    caption: TextStyle(
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w400,
    ),
    navLabel: TextStyle(
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 11,
      height: 14 / 11,
      fontWeight: FontWeight.w600,
    ),
    examQuestion: TextStyle(
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 25,
      height: 34 / 25,
      fontWeight: FontWeight.w600,
    ),
    examOption: TextStyle(
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.fallback,
      fontSize: 20,
      height: 28 / 20,
      fontWeight: FontWeight.w500,
    ),
  );

  /// Material text theme built from the same styles, so stock widgets match.
  TextTheme toTextTheme(Color text, Color textMuted) {
    return TextTheme(
      displayLarge: hero.copyWith(color: text, fontSize: 44, height: 46 / 44),
      displayMedium: hero.copyWith(color: text),
      displaySmall: screenTitle.copyWith(color: text),
      headlineLarge: screenTitle.copyWith(color: text),
      headlineMedium: screenTitle.copyWith(color: text, fontSize: 28),
      headlineSmall: appBarTitle.copyWith(color: text, fontSize: 24),
      titleLarge: appBarTitle.copyWith(color: text),
      titleMedium: section.copyWith(color: text),
      titleSmall: label.copyWith(color: text),
      bodyLarge: body.copyWith(color: text),
      bodyMedium: bodySmall.copyWith(color: text),
      bodySmall: caption.copyWith(color: textMuted),
      labelLarge: label.copyWith(color: text),
      labelMedium: label.copyWith(color: text, fontSize: 13),
      labelSmall: caption.copyWith(color: textMuted, fontSize: 11),
    );
  }

  @override
  AppTypography copyWith({
    TextStyle? hero,
    TextStyle? screenTitle,
    TextStyle? appBarTitle,
    TextStyle? section,
    TextStyle? number,
    TextStyle? body,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? navLabel,
    TextStyle? examQuestion,
    TextStyle? examOption,
  }) {
    return AppTypography(
      hero: hero ?? this.hero,
      screenTitle: screenTitle ?? this.screenTitle,
      appBarTitle: appBarTitle ?? this.appBarTitle,
      section: section ?? this.section,
      number: number ?? this.number,
      body: body ?? this.body,
      bodyMedium: bodyMedium ?? this.bodyMedium,
      bodySmall: bodySmall ?? this.bodySmall,
      label: label ?? this.label,
      caption: caption ?? this.caption,
      navLabel: navLabel ?? this.navLabel,
      examQuestion: examQuestion ?? this.examQuestion,
      examOption: examOption ?? this.examOption,
    );
  }

  @override
  AppTypography lerp(ThemeExtension<AppTypography>? other, double t) {
    if (other is! AppTypography) return this;
    TextStyle l(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    return AppTypography(
      hero: l(hero, other.hero),
      screenTitle: l(screenTitle, other.screenTitle),
      appBarTitle: l(appBarTitle, other.appBarTitle),
      section: l(section, other.section),
      number: l(number, other.number),
      body: l(body, other.body),
      bodyMedium: l(bodyMedium, other.bodyMedium),
      bodySmall: l(bodySmall, other.bodySmall),
      label: l(label, other.label),
      caption: l(caption, other.caption),
      navLabel: l(navLabel, other.navLabel),
      examQuestion: l(examQuestion, other.examQuestion),
      examOption: l(examOption, other.examOption),
    );
  }
}
