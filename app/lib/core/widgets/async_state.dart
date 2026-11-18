import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/l10n.dart';
import '../router/app_router.dart';
import 'design_system.dart';

/// Loading failed (PLAN 1.15): says what happened and what to do, with a
/// retry. The technical detail only shows in debug builds.
class LoadErrorView extends StatelessWidget {
  const LoadErrorView(this.error, {super.key, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppEmptyState(
      icon: AppIcons.error,
      title: l10n.stateErrorTitle,
      message: kDebugMode
          ? '${l10n.stateErrorBody}\n\n$error'
          : l10n.stateErrorBody,
      action: onRetry == null
          ? null
          : AppButton.outline(label: l10n.stateRetry, onPressed: onRetry),
    );
  }
}

/// The record this screen shows no longer exists (deleted here or on
/// another device).
class GoneView extends StatelessWidget {
  const GoneView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppEmptyState(
      icon: AppIcons.search,
      title: l10n.stateGoneTitle,
      message: l10n.stateGoneBody,
      action: AppButton(
        label: l10n.stateBack,
        onPressed: () =>
            context.canPop() ? context.pop() : context.go(AppRoutes.home),
      ),
    );
  }
}

/// For a screen built around one record (an exam, a group, a question):
/// a whole screen for an error or a deleted record, or null to build the
/// screen normally (loading is left to the screen, which already shows it).
///
/// ```dart
/// final gate = asyncGate(context, examAsync,
///     onRetry: () => ref.invalidate(examByIdProvider(id)));
/// if (gate != null) return gate;
/// ```
Widget? asyncGate<T>(
  BuildContext context,
  AsyncValue<T?> value, {
  VoidCallback? onRetry,
  String? title,
}) {
  final l10n = context.l10n;
  Widget page(Widget body) => Scaffold(
    appBar: AppTopBar(title: title ?? l10n.appTitle),
    body: body,
  );
  if (value.hasError && !value.hasValue) {
    return page(LoadErrorView(value.error!, onRetry: onRetry));
  }
  if (value case AsyncData(value: null)) return page(const GoneView());
  return null;
}
