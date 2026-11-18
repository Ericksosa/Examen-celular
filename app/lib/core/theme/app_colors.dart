import 'package:flutter/material.dart';

/// Color tokens from DESIGN.md §2.1. Widgets read them with `context.colors`;
/// no widget writes a color literal.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.azulProfundo,
    required this.azulClaro,
    required this.brand,
    required this.onBrand,
    required this.onBrandMuted,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.info,
    required this.infoContainer,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.outlineSubtle,
    required this.outline,
    required this.text,
    required this.textMuted,
    required this.disabledBg,
    required this.chartMuted,
    required this.disabledText,
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.onDanger,
    required this.scannerBg,
    required this.scannerViewfinder,
    required this.shadow,
  });

  /// Text on [azulClaro]; scanner base.
  final Color azulProfundo;

  /// Accent on blue (numbers ≥ 24 px), active states, scanner guides.
  final Color azulClaro;

  /// Solid blue of the header and brand pieces. Same in both themes, so
  /// white text keeps AA contrast (DESIGN.md §2.1, dark-theme note).
  final Color brand;
  final Color onBrand;
  final Color onBrandMuted;

  /// Action color: buttons, selection, links, focus.
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;

  final Color info;
  final Color infoContainer;

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color outlineSubtle;
  final Color outline;

  final Color text;
  final Color textMuted;

  final Color disabledBg;

  /// Bars that are not highlighted in charts (Resultados).
  final Color chartMuted;
  final Color disabledText;

  final Color success;
  final Color successContainer;

  /// Text on [successContainer] (Onboarding note).
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color danger;
  final Color dangerContainer;
  final Color onDanger;

  /// The scanner is always dark.
  final Color scannerBg;
  final Color scannerViewfinder;

  /// Base color of the soft card shadows (alpha applied in AppShadows).
  final Color shadow;

  static const AppColors light = AppColors(
    azulProfundo: Color(0xFF063A52),
    azulClaro: Color(0xFFD6F1FA),
    brand: Color(0xFF0075A2),
    onBrand: Color(0xFFFFFFFF),
    onBrandMuted: Color(0xFFEAF7FC),
    primary: Color(0xFF0075A2),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE0F3FA),
    info: Color(0xFF4B57C9),
    infoContainer: Color(0xFFE8EAFB),
    background: Color(0xFFF4F8FA),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFF1F4F9),
    outlineSubtle: Color(0xFFE1EBF0),
    outline: Color(0xFF77839A),
    text: Color(0xFF0F1B33),
    textMuted: Color(0xFF5A6478),
    disabledBg: Color(0xFFE8ECF2),
    chartMuted: Color(0xFFD5DCE8),
    disabledText: Color(0xFF667085),
    success: Color(0xFF2B7A2F),
    successContainer: Color(0xFFE2F2DF),
    onSuccessContainer: Color(0xFF1D5420),
    warning: Color(0xFF8F5A00),
    warningContainer: Color(0xFFFCEFD6),
    onWarningContainer: Color(0xFF5A3800),
    danger: Color(0xFFB3261E),
    dangerContainer: Color(0xFFFBE3E1),
    onDanger: Color(0xFFFFFFFF),
    scannerBg: Color(0xFF04202E),
    scannerViewfinder: Color(0xFF0A3346),
    shadow: Color(0xFF0075A2),
  );

  static const AppColors dark = AppColors(
    azulProfundo: Color(0xFF063A52),
    azulClaro: Color(0xFFD6F1FA),
    brand: Color(0xFF0075A2),
    onBrand: Color(0xFFFFFFFF),
    onBrandMuted: Color(0xFFEAF7FC),
    primary: Color(0xFF5CC8EC),
    // White on #5CC8EC fails AA; deep blue gives ~7:1.
    onPrimary: Color(0xFF063A52),
    primaryContainer: Color(0xFF0B3C52),
    info: Color(0xFFA9B1FF),
    infoContainer: Color(0xFF232A5C),
    background: Color(0xFF0B1820),
    surface: Color(0xFF151F35),
    surfaceVariant: Color(0xFF1D2840),
    outlineSubtle: Color(0xFF264050),
    outline: Color(0xFF7D8AA6),
    text: Color(0xFFE8EDF7),
    textMuted: Color(0xFFA7B1C5),
    disabledBg: Color(0xFF222C42),
    chartMuted: Color(0xFF34405A),
    disabledText: Color(0xFF8792A8),
    success: Color(0xFF7FD07F),
    successContainer: Color(0xFF18331A),
    onSuccessContainer: Color(0xFFBFE6BC),
    warning: Color(0xFFF0B65A),
    warningContainer: Color(0xFF33260F),
    onWarningContainer: Color(0xFFF0B65A),
    danger: Color(0xFFFF8A80),
    dangerContainer: Color(0xFF3A1715),
    // Dark danger is light coral: text on it must be dark.
    onDanger: Color(0xFF3A1715),
    scannerBg: Color(0xFF04202E),
    scannerViewfinder: Color(0xFF0A3346),
    shadow: Color(0xFF000000),
  );

  @override
  AppColors copyWith({
    Color? azulProfundo,
    Color? azulClaro,
    Color? brand,
    Color? onBrand,
    Color? onBrandMuted,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? info,
    Color? infoContainer,
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? outlineSubtle,
    Color? outline,
    Color? text,
    Color? textMuted,
    Color? disabledBg,
    Color? chartMuted,
    Color? disabledText,
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? danger,
    Color? dangerContainer,
    Color? onDanger,
    Color? scannerBg,
    Color? scannerViewfinder,
    Color? shadow,
  }) {
    return AppColors(
      azulProfundo: azulProfundo ?? this.azulProfundo,
      azulClaro: azulClaro ?? this.azulClaro,
      brand: brand ?? this.brand,
      onBrand: onBrand ?? this.onBrand,
      onBrandMuted: onBrandMuted ?? this.onBrandMuted,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      outlineSubtle: outlineSubtle ?? this.outlineSubtle,
      outline: outline ?? this.outline,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      disabledBg: disabledBg ?? this.disabledBg,
      chartMuted: chartMuted ?? this.chartMuted,
      disabledText: disabledText ?? this.disabledText,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      onDanger: onDanger ?? this.onDanger,
      scannerBg: scannerBg ?? this.scannerBg,
      scannerViewfinder: scannerViewfinder ?? this.scannerViewfinder,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      azulProfundo: l(azulProfundo, other.azulProfundo),
      azulClaro: l(azulClaro, other.azulClaro),
      brand: l(brand, other.brand),
      onBrand: l(onBrand, other.onBrand),
      onBrandMuted: l(onBrandMuted, other.onBrandMuted),
      primary: l(primary, other.primary),
      onPrimary: l(onPrimary, other.onPrimary),
      primaryContainer: l(primaryContainer, other.primaryContainer),
      info: l(info, other.info),
      infoContainer: l(infoContainer, other.infoContainer),
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceVariant: l(surfaceVariant, other.surfaceVariant),
      outlineSubtle: l(outlineSubtle, other.outlineSubtle),
      outline: l(outline, other.outline),
      text: l(text, other.text),
      textMuted: l(textMuted, other.textMuted),
      disabledBg: l(disabledBg, other.disabledBg),
      chartMuted: l(chartMuted, other.chartMuted),
      disabledText: l(disabledText, other.disabledText),
      success: l(success, other.success),
      successContainer: l(successContainer, other.successContainer),
      onSuccessContainer: l(onSuccessContainer, other.onSuccessContainer),
      warning: l(warning, other.warning),
      warningContainer: l(warningContainer, other.warningContainer),
      onWarningContainer: l(onWarningContainer, other.onWarningContainer),
      danger: l(danger, other.danger),
      dangerContainer: l(dangerContainer, other.dangerContainer),
      onDanger: l(onDanger, other.onDanger),
      scannerBg: l(scannerBg, other.scannerBg),
      scannerViewfinder: l(scannerViewfinder, other.scannerViewfinder),
      shadow: l(shadow, other.shadow),
    );
  }
}
