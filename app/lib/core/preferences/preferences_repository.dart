import 'package:drift/drift.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';

enum PaperSize { letter, a4 }

/// Device preferences (onboarding and Configuración).
class Preferences {
  const Preferences({
    this.onboardingDone = false,
    this.teacherName = '',
    this.languageCode = 'es',
    this.curriculumModuleId,
    this.gradeScale = 100,
    this.passMark = 70,
    this.paper = PaperSize.letter,
    this.themeMode = ThemeMode.system,
    this.premiumProductId,
    this.premiumVerifiedAt,
  });

  final bool onboardingDone;

  /// Printed on the exams; may be empty.
  final String teacherName;
  final String languageCode;

  /// Chosen curriculum module; null until chosen (then the first country
  /// module is shown).
  final String? curriculumModuleId;

  /// Maximum grade of new exams (100, 20, 10…).
  final double gradeScale;

  /// Minimum passing grade on [gradeScale].
  final double passMark;
  final PaperSize paper;
  final ThemeMode themeMode;

  /// Premium subscription last confirmed by the store (task 1.14).
  final String? premiumProductId;
  final DateTime? premiumVerifiedAt;

  static const String kOnboardingDone = 'onboarding_done';
  static const String kTeacherName = 'teacher_name';
  static const String kLanguage = 'language';
  static const String kCurriculum = 'curriculum_module_id';
  static const String kGradeScale = 'grade_scale';
  static const String kPassMark = 'pass_mark';
  static const String kPaper = 'paper';
  static const String kTheme = 'theme';
  static const String kPremiumProduct = 'premium_product';
  static const String kPremiumVerifiedAt = 'premium_verified_at';

  static Preferences fromMap(Map<String, String> m) {
    T byName<T extends Enum>(List<T> values, String? name, T fallback) =>
        values.where((v) => v.name == name).firstOrNull ?? fallback;
    return Preferences(
      onboardingDone: m[kOnboardingDone] == 'true',
      teacherName: m[kTeacherName] ?? '',
      languageCode: m[kLanguage] ?? 'es',
      curriculumModuleId: m[kCurriculum],
      gradeScale: double.tryParse(m[kGradeScale] ?? '') ?? 100,
      passMark: double.tryParse(m[kPassMark] ?? '') ?? 70,
      paper: byName(PaperSize.values, m[kPaper], PaperSize.letter),
      themeMode: byName(ThemeMode.values, m[kTheme], ThemeMode.system),
      premiumProductId: m[kPremiumProduct],
      premiumVerifiedAt: DateTime.tryParse(m[kPremiumVerifiedAt] ?? ''),
    );
  }
}

/// Key/value storage of [Preferences] in `app_preferences`.
class PreferencesRepository {
  PreferencesRepository(this._db);

  final AppDatabase _db;

  Stream<Preferences> watch() => _db
      .select(_db.appPreferences)
      .watch()
      .map(
        (rows) => Preferences.fromMap({for (final r in rows) r.key: r.value}),
      );

  Future<Preferences> get() async => Preferences.fromMap({
    for (final r in await _db.select(_db.appPreferences).get()) r.key: r.value,
  });

  /// Writes several values at once; a null value removes the key.
  Future<void> setAll(Map<String, String?> values) => _db.transaction(() async {
    for (final e in values.entries) {
      if (e.value == null) {
        await (_db.delete(
          _db.appPreferences,
        )..where((p) => p.key.equals(e.key))).go();
      } else {
        await _db
            .into(_db.appPreferences)
            .insertOnConflictUpdate(
              AppPreferencesCompanion.insert(
                key: e.key,
                value: e.value!,
                updatedAt: Value(DateTime.now()),
              ),
            );
      }
    }
  });

  Future<void> set(String key, String? value) => setAll({key: value});

  Future<void> setTheme(ThemeMode mode) => set(Preferences.kTheme, mode.name);

  Future<void> setGradeScale(double scale, double passMark) => setAll({
    Preferences.kGradeScale: _num(scale),
    Preferences.kPassMark: _num(passMark),
  });

  Future<void> setCurriculum(String? moduleId) =>
      set(Preferences.kCurriculum, moduleId);

  Future<void> completeOnboarding({
    required String teacherName,
    required String? curriculumModuleId,
    required double gradeScale,
    required double passMark,
  }) => setAll({
    Preferences.kTeacherName: teacherName.trim(),
    Preferences.kCurriculum: curriculumModuleId,
    Preferences.kGradeScale: _num(gradeScale),
    Preferences.kPassMark: _num(passMark),
    Preferences.kOnboardingDone: 'true',
  });

  static String _num(double v) =>
      v == v.truncateToDouble() ? '${v.toInt()}' : '$v';
}

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => PreferencesRepository(ref.watch(appDatabaseProvider)),
);

/// Current preferences. `main` waits for the first value so the router
/// knows whether to show the onboarding.
final preferencesProvider = StreamProvider<Preferences>(
  (ref) => ref.watch(preferencesRepositoryProvider).watch(),
);
