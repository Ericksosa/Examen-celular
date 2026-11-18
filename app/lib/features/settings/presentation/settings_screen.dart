import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:file_picker/file_picker.dart';

import '../../../core/backup/backup_service.dart';
import '../../../core/export/save_file.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/preferences/preferences_repository.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/design_system.dart';
import '../../curriculum/data/curriculum_repository.dart';
import '../../exams/domain/exam_enums.dart';
import '../../subscription/domain/entitlements.dart';
import 'onboarding_screen.dart';

/// App version shown in Configuración (keep in sync with pubspec.yaml).
const String appVersion = '1.0.0';

/// Name of the chosen curriculum module (else the first country module).
final currentCurriculumNameProvider = FutureProvider.autoDispose<String>((
  ref,
) async {
  final chosen = ref.watch(preferencesProvider).value?.curriculumModuleId;
  final modules = await ref.watch(curriculumModulesProvider.future);
  if (modules.isEmpty) return '';
  final country = modules.where((m) => m.country.isNotEmpty);
  final module =
      modules.where((m) => m.id == chosen).firstOrNull ??
      (country.isNotEmpty ? country.first : modules.first);
  return curriculumDisplayName(module);
});

/// Configuración (mocks/Configuración.png): account card, plan, preferences
/// and data.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final premium = ref.watch(entitlementsProvider).isPremium;
    final curriculum = ref.watch(currentCurriculumNameProvider).value ?? '';
    final prefs = ref.watch(preferencesProvider).value ?? const Preferences();
    final repo = ref.read(preferencesRepositoryProvider);

    void comingSoon(String message) => infoDialog(
      context,
      title: l10n.settingsComingSoonTitle,
      message: message,
    );

    Future<void> pickCurriculum() async {
      final modules = await ref.read(curriculumModulesProvider.future);
      if (!context.mounted) return;
      final picked = await showChoiceSheet<String>(
        context,
        title: l10n.settingsCurriculum,
        selected: prefs.curriculumModuleId,
        options: [
          for (final m in modules)
            (
              m.id,
              m.country.isEmpty
                  ? l10n.onboardingCurriculumOther
                  : curriculumDisplayName(m),
            ),
        ],
      );
      if (picked?.value != null) await repo.setCurriculum(picked!.value);
    }

    Future<void> pickScale() async {
      // Each scale with a passing grade of 70 %, 65 % or 60 %.
      final options = <(double, double)>{
        for (final (max, _) in gradeScales)
          for (final share in const [0.7, 0.65, 0.6])
            (max, (max * share).roundToDouble()),
      };
      final picked = await showChoiceSheet<(double, double)>(
        context,
        title: l10n.settingsGradeScaleTitle,
        selected: (prefs.gradeScale, prefs.passMark),
        options: [
          for (final v in options)
            (
              v,
              l10n.settingsGradeScaleValue(
                ExamScoring.format(v.$1),
                ExamScoring.format(v.$2),
              ),
            ),
        ],
      );
      final v = picked?.value;
      if (v != null) await repo.setGradeScale(v.$1, v.$2);
    }

    Future<void> pickTheme() async {
      final picked = await showChoiceSheet<ThemeMode>(
        context,
        title: l10n.settingsTheme,
        selected: prefs.themeMode,
        options: [
          (ThemeMode.system, l10n.settingsThemeSystem),
          (ThemeMode.light, l10n.settingsThemeLight),
          (ThemeMode.dark, l10n.settingsThemeDark),
        ],
      );
      final v = picked?.value;
      if (v != null) await repo.setTheme(v);
    }

    return Scaffold(
      appBar: AppTopBar(title: l10n.navSettings),
      body: AppListBody(
        children: [
          const SizedBox(height: AppSpacing.s4),
          _AccountCard(onTap: () => context.push(AppRoutes.account)),
          const SizedBox(height: AppSpacing.s16),
          AppSettingsGroup(
            label: l10n.settingsSectionPlan,
            children: [
              AppSettingsRow(
                icon: AppIcons.star,
                label: l10n.settingsCurrentPlan,
                value: premium
                    ? l10n.settingsPlanPremium
                    : l10n.settingsPlanFree,
                onTap: () => context.push(AppRoutes.plans),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          AppSettingsGroup(
            label: l10n.settingsSectionPreferences,
            children: [
              AppSettingsRow(
                label: l10n.settingsLanguage,
                value: l10n.settingsLanguageSpanish,
                onTap: () => comingSoon(l10n.settingsLanguageSoon),
              ),
              AppSettingsRow(
                label: l10n.settingsCurriculum,
                value: curriculum,
                onTap: pickCurriculum,
              ),
              AppSettingsRow(
                label: l10n.settingsGradeScale,
                value: l10n.settingsGradeScaleValue(
                  ExamScoring.format(prefs.gradeScale),
                  ExamScoring.format(prefs.passMark),
                ),
                onTap: pickScale,
              ),
              AppSettingsRow(
                label: l10n.settingsPaper,
                value: prefs.paper == PaperSize.a4
                    ? l10n.settingsPaperA4
                    : l10n.settingsPaperLetter,
                onTap: () async {
                  final picked = await showChoiceSheet<PaperSize>(
                    context,
                    title: l10n.settingsPaper,
                    selected: prefs.paper,
                    options: [
                      (PaperSize.letter, l10n.settingsPaperLetter),
                      (PaperSize.a4, l10n.settingsPaperA4),
                    ],
                  );
                  final v = picked?.value;
                  if (v != null) {
                    await repo.set(Preferences.kPaper, v.name);
                  }
                },
              ),
              AppSettingsRow(
                label: l10n.settingsTheme,
                value: switch (prefs.themeMode) {
                  ThemeMode.system => l10n.settingsThemeSystem,
                  ThemeMode.light => l10n.settingsThemeLight,
                  ThemeMode.dark => l10n.settingsThemeDark,
                },
                onTap: pickTheme,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          AppSettingsGroup(
            label: l10n.settingsSectionData,
            children: [
              AppSettingsRow(
                icon: AppIcons.download,
                label: l10n.settingsExportBackup,
                onTap: () => _exportBackup(context, ref),
              ),
              AppSettingsRow(
                icon: AppIcons.upload,
                label: l10n.settingsImportBackup,
                onTap: () => _importBackup(context, ref),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              l10n.settingsFooter(appVersion),
              style: context.type.caption.copyWith(color: c.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  try {
    final bytes = await ref.read(backupServiceProvider).export();
    final d = DateTime.now();
    final day =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    final saved = await saveFileAs(
      fileName: 'examen-en-celular-respaldo-$day.zip',
      bytes: bytes,
      mimeType: 'application/zip',
    );
    if (saved && context.mounted) {
      showAppMessage(context, l10n.settingsBackupSaved);
    }
  } on Object catch (e) {
    if (context.mounted) showAppMessage(context, l10n.exportFailed('$e'));
  }
}

Future<void> _importBackup(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['zip'],
  );
  if (file == null || !context.mounted) return;
  final bytes = await file.readAsBytes();
  final service = ref.read(backupServiceProvider);
  final Map<String, int> counts;
  try {
    counts = service.peek(bytes);
  } on FormatException {
    if (context.mounted) showAppMessage(context, l10n.settingsBackupInvalid);
    return;
  }
  if (!context.mounted) return;
  final ok = await confirmDialog(
    context,
    message: l10n.settingsBackupRestoreConfirm(
      counts['groups'] ?? 0,
      counts['students'] ?? 0,
      counts['exams'] ?? 0,
      counts['questions'] ?? 0,
    ),
    confirm: l10n.settingsBackupRestore,
  );
  if (!ok) return;
  await service.restore(bytes);
  if (context.mounted) showAppMessage(context, l10n.settingsBackupRestored);
}

/// Blue card: no account yet, data only on this device, "Respaldar".
class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    // Large system text: the "Respaldar" pill goes under the text so the
    // row never overflows (PLAN 1.15).
    final large = largeText(context);
    final children = <Widget>[
      Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: c.onBrand.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: AppIcon(AppIcons.phone, size: 22, color: c.onBrand),
        ),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Text(
              l10n.settingsNoAccountTitle,
              style: t.body.copyWith(
                fontWeight: FontWeight.w700,
                color: c.onBrand,
              ),
            ),
            Text(
              l10n.settingsNoAccountBody,
              style: t.bodySmall.copyWith(
                fontSize: 13,
                height: 18 / 13,
                color: c.onBrandMuted,
              ),
            ),
          ],
        ),
      ),
    ];
    final pill = DecoratedBox(
      decoration: ShapeDecoration(
        color: c.azulClaro,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Text(
          l10n.settingsBackup,
          style: t.label.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: c.azulProfundo,
          ),
        ),
      ),
    );
    return AppCard.brand(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: large
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Row(spacing: 14, children: children),
                pill,
              ],
            )
          : Row(spacing: 14, children: [...children, pill]),
    );
  }
}
