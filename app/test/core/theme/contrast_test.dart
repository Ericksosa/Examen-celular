import 'dart:math' as math;

import 'package:examen_app/core/theme/app_theme.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.x relative luminance.
double _luminance(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('contrast helper matches known values', () {
    expect(
      contrast(const Color(0xFF000000), const Color(0xFFFFFFFF)),
      closeTo(21, 0.01),
    );
  });

  for (final (name, c) in [
    ('light', AppColors.light),
    ('dark', AppColors.dark),
  ]) {
    group('$name theme', () {
      // Normal text: ≥ 4.5:1.
      final text = <String, (Color, Color)>{
        'text / background': (c.text, c.background),
        'text / surface': (c.text, c.surface),
        'text / surfaceVariant': (c.text, c.surfaceVariant),
        'text / primaryContainer': (c.text, c.primaryContainer),
        'textMuted / background': (c.textMuted, c.background),
        'textMuted / surface': (c.textMuted, c.surface),
        'textMuted / surfaceVariant': (c.textMuted, c.surfaceVariant),
        'onPrimary / primary': (c.onPrimary, c.primary),
        'primary / surface (links)': (c.primary, c.surface),
        'primary / background': (c.primary, c.background),
        'primary / primaryContainer': (c.primary, c.primaryContainer),
        'onBrand / brand': (c.onBrand, c.brand),
        'onBrandMuted / brand': (c.onBrandMuted, c.brand),
        'azulProfundo / azulClaro': (c.azulProfundo, c.azulClaro),
        'info / infoContainer': (c.info, c.infoContainer),
        'success / successContainer': (c.success, c.successContainer),
        'warning / warningContainer': (c.warning, c.warningContainer),
        'onWarningContainer / warningContainer': (
          c.onWarningContainer,
          c.warningContainer,
        ),
        'danger / dangerContainer': (c.danger, c.dangerContainer),
        'danger / surface': (c.danger, c.surface),
        'onDanger / danger': (c.onDanger, c.danger),
        'background / text (active pill)': (c.background, c.text),
      };
      for (final MapEntry(key: label, value: (fg, bg)) in text.entries) {
        test('$label ≥ 4.5', () {
          expect(contrast(fg, bg), greaterThanOrEqualTo(4.5));
        });
      }

      // Large text (≥ 24 px) and UI components: ≥ 3:1.
      final large = <String, (Color, Color)>{
        'azulClaro numbers / brand': (c.azulClaro, c.brand),
        'outline / surface': (c.outline, c.surface),
        'outline / background': (c.outline, c.background),
        'primary focus ring / background': (c.primary, c.background),
        // WCAG exempts disabled controls; we still keep them readable.
        'disabledText / disabledBg': (c.disabledText, c.disabledBg),
      };
      for (final MapEntry(key: label, value: (fg, bg)) in large.entries) {
        test('$label ≥ 3', () {
          expect(contrast(fg, bg), greaterThanOrEqualTo(3));
        });
      }
    });
  }
}
