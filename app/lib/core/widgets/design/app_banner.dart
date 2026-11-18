import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'app_icons.dart';
import 'tone.dart';

/// Notice banner (DESIGN.md §3 "Aviso"): tone container, icon + text,
/// radius 12. Optional [action] (e.g. an `AppButton.text`).
class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.message,
    this.tone = AppTone.info,
    this.title,
    this.icon,
    this.action,
  });

  final String message;
  final String? title;
  final AppTone tone;

  /// Defaults to an icon that matches the tone.
  final AppIconData? icon;
  final Widget? action;

  static AppIconData defaultIcon(AppTone tone) => switch (tone) {
    AppTone.neutral || AppTone.info || AppTone.accent => AppIcons.info,
    AppTone.success => AppIcons.checkCircle,
    AppTone.warning => AppIcons.warning,
    AppTone.danger => AppIcons.error,
  };

  @override
  Widget build(BuildContext context) {
    final t = tone.resolve(context.colors);
    final type = context.type;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.container,
          borderRadius: BorderRadius.circular(AppRadii.banner),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIcon(
                icon ?? defaultIcon(tone),
                color: t.content,
                size: AppSizes.iconSmall,
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      Text(
                        title!,
                        style: type.label.copyWith(color: t.onContainerText),
                      ),
                    Text(
                      message,
                      style: type.bodySmall.copyWith(color: t.onContainerText),
                    ),
                    if (action != null) ...[
                      const SizedBox(height: AppSpacing.s4),
                      action!,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
