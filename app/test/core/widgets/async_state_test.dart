import 'package:examen_app/core/l10n/l10n.dart';
import 'package:examen_app/core/theme/app_theme.dart';
import 'package:examen_app/core/widgets/async_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget Function(BuildContext) build) => MaterialApp(
  theme: AppTheme.light(),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Builder(builder: build),
);

void main() {
  testWidgets('an error says what to do and retries', (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      _app(
        (context) =>
            asyncGate<int>(
              context,
              AsyncError<int?>(StateError('db'), StackTrace.empty),
              onRetry: () => retried++,
            ) ??
            const Text('screen'),
      ),
    );
    expect(find.text('Algo salió mal'), findsOneWidget);
    expect(find.text('screen'), findsNothing);
    await tester.tap(find.text('Intentar otra vez'));
    expect(retried, 1);
  });

  testWidgets('a deleted record says so instead of loading forever', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        (context) =>
            asyncGate<int>(context, const AsyncData<int?>(null)) ??
            const Text('screen'),
      ),
    );
    expect(find.text('Esto ya no existe'), findsOneWidget);
    expect(find.text('Volver'), findsOneWidget);
  });

  testWidgets('loading and data build the screen itself', (tester) async {
    for (final v in [const AsyncLoading<int?>(), const AsyncData<int?>(3)]) {
      await tester.pumpWidget(
        _app((context) => asyncGate<int>(context, v) ?? const Text('screen')),
      );
      expect(find.text('screen'), findsOneWidget);
    }
  });
}
