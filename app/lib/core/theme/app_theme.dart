import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

export 'app_colors.dart';
export 'app_shadows.dart';
export 'app_spacing.dart';
export 'app_typography.dart';
export 'theme_context.dart';

/// App-wide Material 3 theme built only from the DESIGN.md tokens.
abstract final class AppTheme {
  /// Bundled Noto Sans (see pubspec.yaml), used on every platform.
  static const String fontFamily = AppFonts.body;

  /// Covers math symbols missing from NotoSans (≤ ≥ √ ≠ ∞ ∑ ...).
  static const String mathFontFamily = AppFonts.math;

  static ThemeData light() => build(AppColors.light, Brightness.light);

  static ThemeData dark() => build(AppColors.dark, Brightness.dark);

  static ThemeData build(AppColors c, Brightness brightness) {
    const type = AppTypography.standard;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primaryContainer,
      onPrimaryContainer: c.text,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      secondaryContainer: c.primaryContainer,
      onSecondaryContainer: c.text,
      tertiary: c.info,
      onTertiary: c.surface,
      tertiaryContainer: c.infoContainer,
      onTertiaryContainer: c.info,
      error: c.danger,
      onError: c.onDanger,
      errorContainer: c.dangerContainer,
      onErrorContainer: c.danger,
      surface: c.surface,
      onSurface: c.text,
      onSurfaceVariant: c.textMuted,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surfaceVariant,
      surfaceContainerHigh: c.surfaceVariant,
      surfaceContainerHighest: c.surfaceVariant,
      outline: c.outline,
      outlineVariant: c.outlineSubtle,
      shadow: c.shadow,
      scrim: c.scannerBg,
      inverseSurface: c.text,
      onInverseSurface: c.background,
      inversePrimary: c.azulClaro,
      surfaceTint: Colors.transparent,
    );
    final textTheme = type.toTextTheme(c.text, c.textMuted);

    const pill = StadiumBorder();
    const buttonSize = Size(AppSizes.minTouch, AppSizes.button);
    const buttonPadding = EdgeInsets.symmetric(horizontal: AppSpacing.s20);
    final labelStyle = WidgetStatePropertyAll(type.label);

    OutlineInputBorder fieldBorder(Color color, double width) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,
      primaryTextTheme: type.toTextTheme(c.onBrand, c.onBrandMuted),
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      dividerColor: c.outlineSubtle,
      disabledColor: c.disabledText,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: [c, type],
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: type.appBarTitle.copyWith(color: c.text),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(buttonSize),
          padding: const WidgetStatePropertyAll(buttonPadding),
          shape: const WidgetStatePropertyAll(pill),
          textStyle: labelStyle,
          iconSize: const WidgetStatePropertyAll(AppSizes.iconInline),
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? c.disabledBg : c.primary,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.disabled) ? c.disabledText : c.onPrimary,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(buttonSize),
          padding: const WidgetStatePropertyAll(buttonPadding),
          shape: const WidgetStatePropertyAll(pill),
          textStyle: labelStyle,
          iconSize: const WidgetStatePropertyAll(AppSizes.iconInline),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? c.disabledBg : c.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? c.disabledText : c.text,
          ),
          side: WidgetStateProperty.resolveWith(
            (s) => BorderSide(
              color: s.contains(WidgetState.disabled) ? c.disabledBg : c.text,
              width: AppSizes.border,
            ),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(AppSizes.minTouch, AppSizes.minTouch),
          ),
          shape: const WidgetStatePropertyAll(pill),
          textStyle: labelStyle,
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.disabled) ? c.disabledText : c.primary,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(buttonSize),
          shape: const WidgetStatePropertyAll(pill),
          textStyle: labelStyle,
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: WidgetStatePropertyAll(c.surface),
          foregroundColor: WidgetStatePropertyAll(c.primary),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(AppSizes.minTouch, AppSizes.minTouch),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? c.disabledText : c.text,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        shape: pill,
        elevation: 2,
        extendedTextStyle: type.label,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s16 - 2,
        ),
        labelStyle: type.body.copyWith(color: c.textMuted),
        floatingLabelStyle: type.label.copyWith(color: c.primary),
        hintStyle: type.body.copyWith(color: c.textMuted),
        helperStyle: type.caption.copyWith(color: c.textMuted),
        errorStyle: type.caption.copyWith(color: c.danger),
        prefixIconColor: c.textMuted,
        suffixIconColor: c.textMuted,
        border: fieldBorder(c.outline, AppSizes.border),
        enabledBorder: fieldBorder(c.outline, AppSizes.border),
        focusedBorder: fieldBorder(c.primary, AppSizes.borderStrong),
        errorBorder: fieldBorder(c.danger, AppSizes.borderStrong),
        focusedErrorBorder: fieldBorder(c.danger, AppSizes.borderStrong),
        disabledBorder: fieldBorder(c.disabledBg, AppSizes.border),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: c.outlineSubtle, width: AppSizes.borderThin),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(
          side: BorderSide(color: c.outline, width: AppSizes.borderThin),
        ),
        backgroundColor: c.surface,
        selectedColor: c.text,
        disabledColor: c.disabledBg,
        labelStyle: type.label.copyWith(fontSize: 13, color: c.text),
        secondaryLabelStyle: type.label.copyWith(
          fontSize: 13,
          color: c.background,
        ),
        checkmarkColor: c.background,
        side: BorderSide(color: c.outline, width: AppSizes.borderThin),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          textStyle: WidgetStatePropertyAll(type.label.copyWith(fontSize: 13)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? c.text : c.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? c.background : c.text,
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: c.outline, width: AppSizes.borderThin),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: AppSizes.navBar,
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => type.navLabel.copyWith(
            color: s.contains(WidgetState.selected) ? c.primary : c.textMuted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: AppSizes.icon,
            color: s.contains(WidgetState.selected) ? c.primary : c.textMuted,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.primaryContainer,
        selectedIconTheme: IconThemeData(color: c.primary),
        unselectedIconTheme: IconThemeData(color: c.textMuted),
        selectedLabelTextStyle: type.label.copyWith(color: c.primary),
        unselectedLabelTextStyle: type.label.copyWith(color: c.textMuted),
      ),
      navigationDrawerTheme: NavigationDrawerThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.primaryContainer,
        indicatorShape: pill,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => type.label.copyWith(
            color: s.contains(WidgetState.selected) ? c.primary : c.text,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.disabledText
              : (s.contains(WidgetState.selected) ? c.onPrimary : c.surface),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.disabledBg
              : (s.contains(WidgetState.selected) ? c.primary : c.outline),
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: const CircleBorder(),
        side: BorderSide(color: c.outline, width: AppSizes.border),
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.primary : c.surface,
        ),
        checkColor: WidgetStatePropertyAll(c.onPrimary),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.primary : c.outline,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        linearTrackColor: c.surfaceVariant,
        circularTrackColor: c.surfaceVariant,
        linearMinHeight: AppSizes.progressBar,
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      dividerTheme: DividerThemeData(
        color: c.outlineSubtle,
        thickness: AppSizes.borderThin,
        space: AppSpacing.s16,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.textMuted,
        textColor: c.text,
        titleTextStyle: type.bodyMedium.copyWith(color: c.text),
        subtitleTextStyle: type.bodySmall.copyWith(color: c.textMuted),
        minTileHeight: AppSizes.minTouch,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.toast),
        ),
        titleTextStyle: type.section.copyWith(color: c.text),
        contentTextStyle: type.body.copyWith(color: c.text),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: c.outline,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.toast),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.text,
        contentTextStyle: type.bodySmall.copyWith(color: c.background),
        actionTextColor: c.azulClaro,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.banner),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.text,
          borderRadius: BorderRadius.circular(AppRadii.banner),
        ),
        textStyle: type.caption.copyWith(color: c.background),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        textStyle: type.body.copyWith(color: c.text),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: c.primary,
        unselectedLabelColor: c.textMuted,
        labelStyle: type.label,
        unselectedLabelStyle: type.label,
        indicatorColor: c.primary,
        dividerColor: c.outlineSubtle,
      ),
      iconTheme: IconThemeData(color: c.text, size: AppSizes.icon),
      focusColor: c.primary.withValues(alpha: 0.12),
    );
  }
}
