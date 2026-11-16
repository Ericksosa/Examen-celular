import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the teacher's plan allows. The single place every feature asks
/// before applying a free-plan limit. Purchases arrive in task 1.14; until
/// then everyone is on the free plan.
class Entitlements {
  const Entitlements({
    required this.isPremium,
    this.maxActiveExams,
    this.maxStudentsPerExam,
  });

  /// Free plan limits from VISION §10.
  // TODO(erick): confirm the free-plan limits (task 1.14).
  static const Entitlements free = Entitlements(
    isPremium: false,
    maxActiveExams: 3,
    maxStudentsPerExam: 40,
  );

  static const Entitlements premium = Entitlements(isPremium: true);

  final bool isPremium;

  /// Null = unlimited. "Active" = not deleted and not yet graded.
  final int? maxActiveExams;

  /// Null = unlimited. Enforced when printing/scanning (tasks 1.6, 1.7).
  final int? maxStudentsPerExam;

  bool canCreateExam({required int activeExams}) =>
      maxActiveExams == null || activeExams < maxActiveExams!;
}

/// Current plan. Task 1.14 replaces this with the subscription state.
final entitlementsProvider = Provider<Entitlements>((ref) => Entitlements.free);
