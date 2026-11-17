import 'package:examen_app/core/widgets/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_harness.dart';

Widget _gallery() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s16,
    children: [
      AppButton(label: 'Escanear', icon: Icons.add_rounded, onPressed: () {}),
      AppButton.outline(label: 'Ver notas', onPressed: () {}),
      AppButton.text(label: 'Ver todo', onPressed: () {}),
      AppButton.destructive(label: 'Eliminar', onPressed: () {}),
      const AppButton(label: 'No disponible', onPressed: null),
      const AppTextField(label: 'Nombre', hint: 'Ej.: Fracciones'),
      const AppTextField(label: 'Apellido', errorText: 'Escribe un nombre.'),
      const AppSearchField(hint: 'Buscar'),
      AppSelectField<int>(
        label: 'Grupo',
        hint: 'Elige',
        value: null,
        items: const [AppSelectItem(1, '3.º B')],
        onChanged: (_) {},
      ),
      AppCheckbox(value: true, label: 'Barajar', onChanged: (_) {}),
      AppCard(onTap: () {}, child: const Text('Tarjeta')),
      const AppCard.brand(child: Text('Premium')),
      const StatusChip(label: 'Corregido', tone: AppTone.success),
      AppFilterPill(label: 'Todos', selected: true, onTap: () {}),
      const ScanCorners(child: SizedBox(height: 60)),
      const AppSteps(labels: ['Detalles', 'Preguntas', 'Imprimir'], current: 1),
      const TrafficLightPill(status: PresenceStatus.away),
      AnswerOption(
        letter: 'B',
        selected: true,
        onTap: () {},
        child: const Text('3/4'),
      ),
      AnswerOption(
        letter: 'C',
        selected: false,
        onTap: () {},
        child: const Text('2/8'),
      ),
      const AppBanner(message: 'Aviso', tone: AppTone.warning),
      const AppProgressBar(
        value: 0.5,
        semanticLabel: 'Progreso',
        semanticValue: '10 de 20',
      ),
      const BubbleProgress(
        total: 5,
        answered: {0, 1},
        current: 2,
        semanticLabel: 'Avance',
        semanticValue: '2 de 5',
      ),
      AppNavigationBar(
        selectedIndex: 0,
        onSelected: (_) {},
        items: const [
          AppNavItem(icon: Icons.home_rounded, label: 'Inicio'),
          AppNavItem(icon: Icons.groups_rounded, label: 'Grupos'),
          AppNavItem(icon: Icons.assignment_rounded, label: 'Exámenes'),
          AppNavItem(icon: Icons.menu_book_rounded, label: 'Banco'),
          AppNavItem(icon: Icons.bar_chart_rounded, label: 'Informes'),
        ],
      ),
    ],
  );
}

void _tallView(WidgetTester tester, double height) {
  tester.view.physicalSize = Size(1080, height);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('components render and meet guidelines ($mode)', (
      tester,
    ) async {
      _tallView(tester, 6000);
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(harness(_gallery(), dark: dark));
      expect(tester.takeException(), isNull);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }

  testWidgets('components survive 200 % text on a phone', (tester) async {
    _tallView(tester, 14000);
    await tester.pumpWidget(harness(_gallery(), textScale: 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('semantics: selection, buttons, steps and progress', (
    tester,
  ) async {
    _tallView(tester, 6000);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(harness(_gallery()));

    // Selected answer option exposes selected + button.
    expect(
      tester.getSemantics(find.text('3/4')),
      isSemantics(isSelected: true, isButton: true),
    );
    expect(
      tester.getSemantics(find.text('2/8')),
      isSemantics(isSelected: false, isButton: true),
    );

    // Buttons have their text as label; the disabled one is not enabled.
    expect(
      tester.getSemantics(find.text('Escanear')),
      isSemantics(label: 'Escanear', isButton: true, isEnabled: true),
    );
    expect(
      tester.getSemantics(find.text('No disponible')),
      isSemantics(isButton: true, isEnabled: false),
    );

    // Steps announce position and state.
    expect(
      find.bySemanticsLabel('Paso 2 de 3: Preguntas, paso actual'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Paso 1 de 3: Detalles, completado'),
      findsOneWidget,
    );

    // Progress has a value.
    expect(
      tester.getSemantics(find.bySemanticsLabel('Progreso')),
      isSemantics(value: '10 de 20'),
    );

    // Checkbox is checked and labeled.
    expect(
      tester.getSemantics(find.text('Barajar')),
      isSemantics(isChecked: true, hasCheckedState: true),
    );

    // Navigation: selected destination.
    expect(
      tester.getSemantics(find.bySemanticsLabel('Inicio')),
      isSemantics(isSelected: true, isButton: true),
    );

    // Field label is merged into the text field.
    expect(
      tester.getSemantics(find.text('Nombre')),
      isSemantics(isTextField: true),
    );

    // Error and presence are shown as text, never color alone.
    expect(find.text('Escribe un nombre.'), findsOneWidget);
    expect(find.text('Salió un momento'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('select field opens a bottom sheet and returns the choice', (
    tester,
  ) async {
    int? picked;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (context, setState) => AppSelectField<int>(
            label: 'Grupo',
            hint: 'Elige',
            value: picked,
            items: const [AppSelectItem(1, '3.º A'), AppSelectItem(2, '3.º B')],
            onChanged: (v) => setState(() => picked = v),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Elige'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3.º B'));
    await tester.pumpAndSettle();
    expect(picked, 2);
    expect(find.text('3.º B'), findsOneWidget);
  });

  testWidgets('blue header overlap card stays tappable on its raised part', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      harness(
        BlueHeader(
          title: 'Hola',
          stats: const [HeaderStat(value: '12', label: 'exámenes')],
          overlapCard: AppCard(
            onTap: () => taps++,
            child: const SizedBox(height: 80, child: Text('Tarjeta')),
          ),
        ),
      ),
    );
    final card = tester.getRect(find.byType(AppCard));
    // 10 px below the card's top edge: inside the 46 px overlap.
    await tester.tapAt(card.topCenter + const Offset(0, 10));
    expect(taps, 1);
  });

  test('theme exposes the token extensions', () {
    final light = AppTheme.light();
    final dark = AppTheme.dark();
    expect(light.extension<AppColors>(), AppColors.light);
    expect(dark.extension<AppColors>(), AppColors.dark);
    expect(light.extension<AppTypography>(), isNotNull);
    expect(light.colorScheme.primary, AppColors.light.primary);
    expect(dark.colorScheme.onPrimary, AppColors.dark.onPrimary);
    expect(light.textTheme.titleMedium?.fontFamily, AppFonts.display);
    expect(light.textTheme.bodyLarge?.fontFamily, AppFonts.body);
  });
}
