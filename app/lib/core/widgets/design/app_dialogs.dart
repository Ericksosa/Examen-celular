import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'app_button.dart';

/// Yes/no confirmation. Returns true when confirmed. [destructive] paints the
/// confirm button in `danger` (DESIGN.md: destructive actions always ask).
Future<bool> confirmDialog(
  BuildContext context, {
  required String message,
  required String confirm,
  String? title,
  bool destructive = true,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: title == null ? null : Text(title),
      content: Text(message),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        0,
        AppSpacing.s16,
        AppSpacing.s16,
      ),
      actions: [
        AppButton.text(
          label: context.l10n.cancel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: confirm,
          variant: destructive
              ? AppButtonVariant.destructive
              : AppButtonVariant.primary,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Information dialog with a single "Entendido" button.
Future<void> infoDialog(
  BuildContext context, {
  required String title,
  required String message,
}) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(title),
    content: Text(message),
    actionsPadding: const EdgeInsets.fromLTRB(
      AppSpacing.s16,
      0,
      AppSpacing.s16,
      AppSpacing.s16,
    ),
    actions: [
      AppButton(
        label: context.l10n.ok,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  ),
);

/// Shows a short message at the bottom (themed snack bar).
void showAppMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
