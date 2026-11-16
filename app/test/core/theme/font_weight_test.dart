import 'dart:io';

import 'package:examen_app/core/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

double _width(String text, FontWeight weight) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 40,
        fontWeight: weight,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  return painter.width;
}

void main() {
  setUpAll(() async {
    final bytes = File('assets/fonts/NotoSans-Variable.ttf').readAsBytesSync();
    final loader = FontLoader(AppTheme.fontFamily)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  });

  test('variable font renders distinct regular, medium and bold weights', () {
    const sample = 'Examen de matemática: 3 × 4 = 12';
    final regular = _width(sample, FontWeight.w400);
    final medium = _width(sample, FontWeight.w500);
    final bold = _width(sample, FontWeight.w700);

    expect(medium, greaterThan(regular));
    expect(bold, greaterThan(medium));
  });
}
