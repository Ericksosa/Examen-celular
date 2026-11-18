import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../../exams/data/exam_versions_repository.dart';
import '../data/submissions_repository.dart';

/// "Empezar de nuevo" (asked by Erick): after confirming, deletes the
/// exam's sheets and grades so the same exam can be given again from
/// scratch; questions and versions stay (new questions included). True when
/// it was done.
Future<bool> restartExam(
  BuildContext context,
  WidgetRef ref, {
  required String examId,
  required String title,
  required int sheets,
}) async {
  final l10n = context.l10n;
  final ok = await confirmDialog(
    context,
    message: l10n.examRestartConfirm(title, sheets),
    confirm: l10n.examRestart,
  );
  if (!ok) return false;
  await ref.read(submissionsRepositoryProvider).restartExam(examId);
  await ref.read(examVersionsRepositoryProvider).sync(examId);
  if (context.mounted) showAppMessage(context, l10n.examRestarted);
  return true;
}
