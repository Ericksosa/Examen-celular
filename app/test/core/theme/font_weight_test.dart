import 'dart:io';

import 'package:examen_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

double _width(
  String text, {
  String family = AppTheme.fontFamily,
  List<String>? fallback,
  FontWeight weight = FontWeight.w400,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: family,
        fontFamilyFallback: fallback,
        fontSize: 40,
        fontWeight: weight,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  return painter.width;
}

Future<void> _loadFont(String family, String path) async {
  final bytes = File(path).readAsBytesSync();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFont(AppTheme.fontFamily, 'assets/fonts/NotoSans-Variable.ttf');
    await _loadFont(AppFonts.display, 'assets/fonts/Lexend-Variable.ttf');
    await _loadFont(
      AppTheme.mathFontFamily,
      'assets/fonts/NotoSansMath-Regular.ttf',
    );
  });

  test('variable font renders distinct regular, medium and bold weights', () {
    const sample = 'Examen de matemática: 3 × 4 = 12';
    final regular = _width(sample, weight: FontWeight.w400);
    final medium = _width(sample, weight: FontWeight.w500);
    final bold = _width(sample, weight: FontWeight.w700);

    expect(medium, greaterThan(regular));
    expect(bold, greaterThan(medium));
  });

  test('bundled Lexend renders distinct weights and differs from NotoSans', () {
    const sample = 'Aa 87 · 07 / 20';
    final regular = _width(sample, family: AppFonts.display);
    final semibold = _width(
      sample,
      family: AppFonts.display,
      weight: FontWeight.w600,
    );
    expect(semibold, greaterThan(regular));
    expect(regular, isNot(_width(sample)));

    final theme = AppTheme.light();
    expect(theme.textTheme.titleMedium?.fontFamily, AppFonts.display);
    expect(theme.textTheme.titleMedium?.fontWeight, FontWeight.w600);
  });

  test('theme falls back to the math font for symbols NotoSans lacks', () {
    final theme = AppTheme.light();
    expect(theme.textTheme.bodyMedium?.fontFamily, AppTheme.fontFamily);
    expect(
      theme.textTheme.bodyMedium?.fontFamilyFallback,
      contains(AppTheme.mathFontFamily),
    );

    for (final symbol in ['≤', '≥', '√']) {
      final withFallback = _width(
        symbol,
        fallback: const [AppTheme.mathFontFamily],
      );
      final mathOnly = _width(symbol, family: AppTheme.mathFontFamily);
      expect(withFallback, mathOnly, reason: '$symbol should use NotoSansMath');
    }
  });
}
