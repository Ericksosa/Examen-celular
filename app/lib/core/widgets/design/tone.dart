import 'package:flutter/widgets.dart';

import '../../theme/app_theme.dart';

/// Semantic tone shared by chips, banners and status pieces. A tone is never
/// the only signal: components always pair it with a bubble/icon and text.
enum AppTone {
  /// Draft, neutral info.
  neutral,

  /// Ready to print, scanning, neutral notices (indigo, not the action blue).
  info,

  /// Correct, graded.
  success,

  /// Doubtful, discarded, left for a moment.
  warning,

  /// Error, wrong, low grade.
  danger,

  /// New / highlighted (light blue).
  accent,
}

/// Background, foreground and dot colors of a tone.
@immutable
class ToneColors {
  const ToneColors(this.container, this.content, this.onContainerText);

  final Color container;

  /// Dot/icon color and chip text.
  final Color content;

  /// Longer text on the container (banners).
  final Color onContainerText;
}

extension AppToneColors on AppTone {
  ToneColors resolve(AppColors c) => switch (this) {
    AppTone.neutral => ToneColors(c.surfaceVariant, c.textMuted, c.text),
    AppTone.info => ToneColors(c.infoContainer, c.info, c.info),
    AppTone.success => ToneColors(
      c.successContainer,
      c.success,
      c.onSuccessContainer,
    ),
    AppTone.warning => ToneColors(
      c.warningContainer,
      c.warning,
      c.onWarningContainer,
    ),
    AppTone.danger => ToneColors(c.dangerContainer, c.danger, c.danger),
    AppTone.accent => ToneColors(c.azulClaro, c.azulProfundo, c.azulProfundo),
  };
}
