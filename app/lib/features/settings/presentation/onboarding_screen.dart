import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/app_database.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/preferences/preferences_repository.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_system.dart';
import '../../curriculum/data/curriculum_repository.dart';
import '../../exams/domain/exam_enums.dart';

/// Grade scales offered on first launch and in Configuración, with their
/// default passing grade (70 %).
const List<(double, double)> gradeScales = [(100, 70), (20, 14), (10, 7)];

/// Display name of a curriculum module without the authority in brackets:
/// "República Dominicana (MINERD)" → "República Dominicana".
String curriculumDisplayName(CurriculumModule m) =>
    m.name.replaceAll(RegExp(r'\s*\(.*\)\s*$'), '');

/// First launch (mocks/Onboarding.png): welcome, how it works, name and
/// curriculum, grade scale. Nothing is saved until the last step.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  /// 0 = welcome, 1..3 = "Paso n de 3".
  int _page = 0;
  static const int _steps = 3;

  final _name = TextEditingController();
  String? _curriculum;
  bool _curriculumTouched = false;
  (double, double) _scale = gradeScales.first;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_page < _steps) {
      setState(() => _page++);
      return;
    }
    setState(() => _saving = true);
    await ref
        .read(preferencesRepositoryProvider)
        .completeOnboarding(
          teacherName: _name.text,
          curriculumModuleId: _curriculum,
          gradeScale: _scale.$1,
          passMark: _scale.$2,
        );
    // The router leaves /welcome by itself when the preference changes.
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final modules = ref.watch(curriculumModulesProvider).value ?? const [];
    if (!_curriculumTouched && _curriculum == null && modules.isNotEmpty) {
      final country = modules.where((m) => m.country.isNotEmpty);
      _curriculum = (country.isNotEmpty ? country.first : modules.first).id;
    }

    final (title, body, content) = switch (_page) {
      0 => (
        l10n.onboardingWelcomeTitle,
        l10n.onboardingWelcomeBody,
        _welcome(context),
      ),
      1 => (l10n.onboardingHowTitle, l10n.onboardingHowBody, _how(context)),
      2 => (
        l10n.onboardingWhereTitle,
        l10n.onboardingWhereBody,
        _where(context, modules),
      ),
      _ => (
        l10n.onboardingGradeTitle,
        l10n.onboardingGradeBody,
        _grade(context),
      ),
    };

    final header = _Header(
      page: _page,
      steps: _steps,
      title: title,
      body: body,
    );
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _page--);
      },
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Large system text: the blue header scrolls with the content,
            // or it would not fit on the screen (PLAN 1.15).
            if (!largeText(context)) header,
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (largeText(context)) header,
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                      child: content,
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                child: Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      flex: 10,
                      child: _page > 0
                          ? AppButton.text(
                              label: l10n.onboardingBack,
                              onPressed: () => setState(() => _page--),
                            )
                          // One app for both roles: students start here.
                          : AppButton.text(
                              label: l10n.onboardingImStudent,
                              onPressed: () => context.go(AppRoutes.student),
                            ),
                    ),
                    Expanded(
                      flex: 16,
                      child: AppButton(
                        label: _page == 0 || _page == _steps
                            ? l10n.onboardingStart
                            : l10n.onboardingContinue,
                        onPressed: _saving ? null : _next,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcome(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        AppSelectField<String>(
          label: l10n.onboardingLanguage,
          value: 'es',
          items: [AppSelectItem('es', l10n.settingsLanguageSpanish)],
          onChanged: (_) {},
        ),
        _OfflineNote(text: l10n.onboardingOfflineNote),
      ],
    );
  }

  Widget _how(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    final steps = [
      (AppIcons.edit, l10n.onboardingHowCreate, l10n.onboardingHowCreateBody),
      (AppIcons.print, l10n.onboardingHowPrint, l10n.onboardingHowPrintBody),
      (AppIcons.scan, l10n.onboardingHowScan, l10n.onboardingHowScanBody),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final (i, (icon, title, body)) in steps.indexed)
          MergeSemantics(
            child: AppCard(
              child: Row(
                spacing: 14,
                children: [
                  AnswerBubble(
                    size: AppSizes.bubbleOption,
                    label: '${i + 1}',
                    state: BubbleState.current,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          title,
                          style: t.body.copyWith(
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                        Text(
                          body,
                          style: t.bodySmall.copyWith(
                            fontSize: 13,
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppIcon(icon, color: c.primary),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _where(BuildContext context, List<CurriculumModule> modules) {
    final l10n = context.l10n;
    final sorted = [
      ...modules.where((m) => m.country.isNotEmpty),
      ...modules.where((m) => m.country.isEmpty),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.onboardingName,
          controller: _name,
          helper: l10n.onboardingNameHelper,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          inputFormatters: [LengthLimitingTextInputFormatter(80)],
        ),
        const SizedBox(height: 16),
        _GroupLabel(l10n.onboardingCurriculum),
        const SizedBox(height: 10),
        for (final m in sorted) ...[
          _RadioCard(
            title: m.country.isEmpty
                ? l10n.onboardingCurriculumOther
                : curriculumDisplayName(m),
            detail: m.country.isEmpty
                ? l10n.onboardingCurriculumOtherDetail
                : l10n.onboardingCurriculumCountryDetail,
            selected: _curriculum == m.id,
            onTap: () => setState(() {
              _curriculum = m.id;
              _curriculumTouched = true;
            }),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 6),
        _OfflineNote(text: l10n.onboardingOfflineNote),
      ],
    );
  }

  Widget _grade(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _GroupLabel(l10n.onboardingGradeScale),
        const SizedBox(height: 10),
        for (final s in gradeScales) ...[
          _RadioCard(
            title: l10n.gradeScaleOption(ExamScoring.format(s.$1)),
            detail: l10n.gradeScalePassDetail(ExamScoring.format(s.$2)),
            selected: _scale == s,
            onTap: () => setState(() => _scale = s),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// Blue header (Onboarding.dc.html): dots, "Paso n de 3", 36 px title and
/// text; bottom corners rounded 22.
class _Header extends StatelessWidget {
  const _Header({
    required this.page,
    required this.steps,
    required this.title,
    required this.body,
  });

  final int page;
  final int steps;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.brand,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(AppRadii.header),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 18,
              children: [
                Row(
                  children: [
                    ExcludeSemantics(
                      child: Row(
                        spacing: 3,
                        children: [
                          for (var i = 0; i <= steps; i++)
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i == page ? c.azulClaro : null,
                                border: i == page
                                    ? null
                                    : Border.all(
                                        color: c.onBrandMuted,
                                        width: 2,
                                      ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (page > 0)
                      Text(
                        l10n.onboardingStep(page, steps),
                        style: t.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          color: c.onBrandMuted,
                        ),
                      ),
                  ],
                ),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: t.hero.copyWith(
                      fontSize: 36,
                      height: 40 / 36,
                      fontWeight: FontWeight.w600,
                      color: c.onBrand,
                    ),
                  ),
                ),
                Text(
                  body,
                  style: t.body.copyWith(
                    fontSize: 15,
                    height: 22 / 15,
                    color: c.onBrandMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: context.type.caption.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.13,
        color: context.colors.text,
      ),
    ),
  );
}

/// Choice card with a radio bubble (Onboarding.dc.html): selected = 2 px
/// `primary` border on `primaryContainer`, else 1.5 px `outline` on white.
class _RadioCard extends StatelessWidget {
  const _RadioCard({
    required this.title,
    required this.detail,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final radius = BorderRadius.circular(AppRadii.card);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: Material(
        color: selected ? c.primaryContainer : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? c.primary : c.outline,
            width: selected ? AppSizes.borderStrong : AppSizes.border,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              spacing: 14,
              children: [
                AnswerBubble(
                  size: AppSizes.bubbleCheckbox,
                  state: selected ? BubbleState.filled : BubbleState.empty,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        title,
                        style: t.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                      Text(
                        detail,
                        style: t.bodySmall.copyWith(
                          fontSize: 13,
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Green note with a check (Onboarding.dc.html: radius 16, 12×14 padding).
class _OfflineNote extends StatelessWidget {
  const _OfflineNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.successContainer,
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              AppIcon(
                AppIcons.check,
                size: 20,
                strokeWidth: 2.5,
                color: c.success,
              ),
              Expanded(
                child: Text(
                  text,
                  style: context.type.bodySmall.copyWith(
                    height: 20 / 14,
                    color: c.onSuccessContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
