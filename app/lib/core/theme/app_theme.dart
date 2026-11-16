import 'package:flutter/material.dart';

/// App-wide Material 3 theme.
abstract final class AppTheme {
  /// Bundled Noto Sans (see pubspec.yaml), used on every platform.
  static const String fontFamily = 'NotoSans';

  /// Covers math symbols missing from NotoSans (≤ ≥ √ ≠ ∞ ∑ ...).
  static const String mathFontFamily = 'NotoSansMath';

  static const Color _seed = Color(0xFF1E5AA8);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      fontFamilyFallback: const [mathFontFamily],
      useMaterial3: true,
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
}
