import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'app_icons.dart';
import 'app_button.dart';
import 'focus_ring.dart';

/// Round 44 px icon button of the top bars, with tooltip and label.
/// [onBrand] = translucent white, for the blue header and the scanner.
class AppCircleIconButton extends StatelessWidget {
  const AppCircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.onBrand = false,
    this.bordered = false,
  });

  final AppIconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool onBrand;

  /// 48 px with a 1.5 px `outline` border (the search button of Exámenes).
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: AppFocusRing(
          child: SizedBox.square(
            dimension: AppSizes.minTouch,
            child: Center(
              child: Material(
                color: onBrand ? c.onBrand.withValues(alpha: 0.1) : c.surface,
                shape: CircleBorder(
                  side: BorderSide(
                    color: onBrand
                        ? c.onBrand.withValues(alpha: 0.18)
                        : bordered
                        ? c.outline
                        : c.outlineSubtle,
                    width: bordered ? AppSizes.border : AppSizes.borderThin,
                  ),
                ),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onPressed,
                  child: SizedBox.square(
                    dimension: bordered ? AppSizes.minTouch : 44,
                    child: AppIcon(
                      icon,
                      size: bordered ? 22 : AppSizes.iconSmall,
                      color: onBrand ? c.onBrand : c.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Back button of detail screens (pops the route).
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onBrand = false, this.onPressed});

  final bool onBrand;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AppCircleIconButton(
      icon: AppIcons.chevronLeft,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onBrand: onBrand,
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
    );
  }
}

/// Top bar of detail screens (DESIGN.md: "Barra de pantallas de detalle"):
/// round back button, `appBarTitle` and an optional subtitle.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.showBack = true,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showBack;

  /// Small widget after the title (e.g. "Borrador guardado").
  final Widget? trailing;

  /// Largest system text scale the bar grows with (PLAN 1.15); above it
  /// the bar's text stops growing so it always fits.
  static const double maxTextScale = 2;

  /// The Scaffold asks for the size before building, so the system text
  /// scale is read from the platform (the same one MediaQuery uses).
  static double get _scale => WidgetsBinding
      .instance
      .platformDispatcher
      .textScaleFactor
      .clamp(1.0, maxTextScale);

  bool get _hasSubtitle => subtitle != null && subtitle!.isNotEmpty;

  @override
  Size get preferredSize {
    // Vertical padding plus one title line (and the subtitle) at 1.0,
    // grown by the text scale; long titles wrap only at normal size.
    var text = _hasSubtitle ? 52.0 : 44.0;
    // The trailing note moves under the title with large text.
    if (trailing != null && _scale > 1.4) text += 18;
    return Size.fromHeight(24 + text * _scale);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Material(
        color: c.background,
        child: SafeArea(
          bottom: false,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: maxTextScale,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                children: [
                  if (showBack) ...[
                    const AppBackButton(),
                    const SizedBox(width: AppSpacing.s12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            // Two lines fit only at normal size.
                            maxLines: _scale > 1 || _hasSubtitle ? 1 : 2,
                            overflow: TextOverflow.ellipsis,
                            style: t.appBarTitle.copyWith(
                              color: c.text,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.22,
                            ),
                          ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodySmall.copyWith(color: c.textMuted),
                          ),
                        // Large text: the small trailing note goes under the
                        // title instead of squeezing it (PLAN 1.15).
                        if (trailing != null && largeText(context)) trailing!,
                      ],
                    ),
                  ),
                  if (!largeText(context)) ?trailing,
                  ...actions,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Big title of the main sections (Grupos, Exámenes, Banco, Informes):
/// `screenTitle`, optional subtitle and a trailing action (Importar, buscar).
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.alignTrailing = CrossAxisAlignment.end,
  });

  final String title;
  final Widget? subtitle;
  final Widget? trailing;
  final CrossAxisAlignment alignTrailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 12),
      child: Row(
        crossAxisAlignment: alignTrailing,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s4,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: t.screenTitle.copyWith(color: c.text),
                  ),
                ),
                if (subtitle != null)
                  DefaultTextStyle.merge(
                    style: t.bodySmall.copyWith(color: c.textMuted),
                    child: subtitle!,
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.s12),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// The screen's main action as a pill at the bottom right, above the
/// navigation bar ("Nuevo grupo", "Nuevo examen").
class AppFloatingAction extends StatelessWidget {
  const AppFloatingAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = AppIcons.plus,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppIconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        0,
        AppSpacing.gutter,
        10,
      ),
      child: Align(
        alignment: Alignment.centerRight,
        heightFactor: 1,
        child: AppButton(label: label, icon: icon, onPressed: onPressed),
      ),
    );
  }
}

/// Section title (`section`) with an optional text action ("Ver todos").
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.trailing,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: context.type.section.copyWith(color: c.text),
              ),
            ),
          ),
          ?trailing,
          if (actionLabel != null)
            AppTextLink(label: actionLabel!, onPressed: onAction),
        ],
      ),
    );
  }
}

/// Centers the content and limits its width (DESIGN.md §5), with the side
/// gutter. Use it inside scroll views.
class AppContent extends StatelessWidget {
  const AppContent({
    super.key,
    required this.child,
    this.maxWidth = AppSizes.mediumContentMax,
    this.student = false,
  });

  final Widget child;
  final double maxWidth;
  final bool student;

  @override
  Widget build(BuildContext context) {
    // heightFactor 1: only centers horizontally; never grows to fill the
    // available height (e.g. inside a bottom bar).
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        // Full width up to maxWidth, so start-aligned content (a Wrap of
        // buttons) is not shrink-wrapped and centered.
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: student
                  ? AppSpacing.gutterStudent
                  : AppSpacing.gutter,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// List screen body: a centered, width-limited `ListView` with the gutter.
class AppListBody extends StatelessWidget {
  const AppListBody({
    super.key,
    required this.children,
    this.maxWidth = AppSizes.mediumContentMax,
    this.bottomPadding = AppSpacing.s24,
  });

  final List<Widget> children;
  final double maxWidth;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.only(bottom: bottomPadding),
      children: [
        for (final w in children) AppContent(maxWidth: maxWidth, child: w),
      ],
    );
  }
}

/// White bar at the bottom with the screen's actions (Cancelar / Guardar).
/// Children share the width.
class AppFooterBar extends StatelessWidget {
  const AppFooterBar({super.key, required this.children, this.top, this.flex});

  final List<Widget> children;

  /// Share of the width of each child (e.g. Cancelar 1 : Siguiente 1.6).
  final List<int>? flex;

  /// Optional line above the buttons (a count, a note).
  final Widget? top;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          top: BorderSide(color: c.outlineSubtle, width: AppSizes.borderThin),
        ),
      ),
      // 12 above, 22 below (the mocks); the system inset replaces the
      // extra 10 when there is one.
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 10),
        child: AppContent(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (top != null) ...[
                  top!,
                  const SizedBox(height: AppSpacing.s8),
                ],
                Row(
                  children: [
                    for (var i = 0; i < children.length; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(flex: flex?[i] ?? 1, child: children[i]),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Group code / initials in a bubble ("3B"), Lexend 600: outlined with a
/// 2 px `text` border, or filled `azulClaro` when [highlight] (the group or
/// exam being worked on).
class CodeBubble extends StatelessWidget {
  const CodeBubble(
    this.text, {
    super.key,
    this.size = AppSizes.bubbleLarge,
    this.highlight = false,
  });

  final String text;
  final double size;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: highlight ? c.azulClaro : Colors.transparent,
            shape: BoxShape.circle,
            border: highlight
                ? null
                : Border.all(color: c.text, width: AppSizes.borderStrong),
          ),
          child: Padding(
            padding: EdgeInsets.all(size * 0.14),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  text,
                  style: context.type
                      .numberOf(size * 0.32)
                      .copyWith(
                        color: highlight ? c.azulProfundo : c.text,
                        height: 1,
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Card row of a list: leading, title, subtitle, trailing; the whole card is
/// tappable. [dense] = the smaller rows of Inicio (radius 20, 15/12 text).
class AppListCard extends StatelessWidget {
  const AppListCard({
    super.key,
    required this.title,
    this.leading,
    this.subtitle,
    this.trailing,
    this.below,
    this.onTap,
    this.titleWidget,
    this.dense = false,
  });

  final String title;

  /// Replaces the plain title (e.g. formatted markup).
  final Widget? titleWidget;
  final Widget? leading;
  final String? subtitle;
  final Widget? trailing;

  /// Extra content under the subtitle (chips).
  final Widget? below;
  final VoidCallback? onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _CardShell(
        onTap: onTap,
        radius: dense ? AppRadii.toast : AppRadii.card,
        child: Padding(
          padding: dense
              ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
              : const EdgeInsets.all(14),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                SizedBox(width: dense ? 12 : 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    titleWidget ??
                        Text(
                          title,
                          style: t.body.copyWith(
                            color: c.text,
                            fontSize: dense ? 15 : 16,
                            height: dense ? 20 / 15 : 22 / 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(
                        subtitle!,
                        style: t.bodySmall.copyWith(
                          color: c.textMuted,
                          fontSize: dense ? 12 : 13,
                          height: dense ? 16 / 12 : 18 / 13,
                        ),
                      ),
                    if (below != null) ...[
                      const SizedBox(height: AppSpacing.s4),
                      below!,
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.s8),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Chevron at the end of tappable rows.
class AppChevron extends StatelessWidget {
  const AppChevron({super.key});

  @override
  Widget build(BuildContext context) => AppIcon(
    AppIcons.chevronRight,
    size: AppSizes.iconSmall,
    color: context.colors.textMuted,
  );
}

class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.child,
    this.onTap,
    this.radius = AppRadii.card,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(this.radius);
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: c.outlineSubtle, width: AppSizes.borderThin),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? child : AppPressable(onTap: onTap, child: child),
    );
  }
}

/// Empty or info state: bubble icon, message, optional action.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.message,
    this.icon = AppIcons.file,
    this.title,
    this.action,
  });

  final String message;
  final String? title;
  final AppIconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: c.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: AppIcon(icon, color: c.primary, size: 30),
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              if (title != null) ...[
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: t.section.copyWith(color: c.text),
                ),
                const SizedBox(height: AppSpacing.s8),
              ],
              Text(
                message,
                textAlign: TextAlign.center,
                style: t.body.copyWith(color: c.textMuted),
              ),
              if (action != null) ...[
                const SizedBox(height: AppSpacing.s20),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Loading indicator for a whole screen body.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

/// Error body (unexpected; shows the error text so it can be reported).
class AppErrorView extends StatelessWidget {
  const AppErrorView(this.error, {super.key});

  final Object error;

  @override
  Widget build(BuildContext context) =>
      AppEmptyState(icon: AppIcons.error, message: '$error');
}

/// Inline text action with no side padding ("Ver todos", "Ver planes"):
/// `primary` 14/700, 48 px tall touch target.
class AppTextLink extends StatelessWidget {
  const AppTextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.underline = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? context.colors.primary;
    return Semantics(
      button: true,
      child: AppFocusRing(
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadii.banner),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: context.type.label.copyWith(
                  fontSize: 14,
                  color: fg,
                  decoration: underline ? TextDecoration.underline : null,
                  decorationColor: fg,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Row of actions at the bottom of a screen, on the background (no bar):
/// "Agregar" / "Importar lista". [flex] gives each child its share.
class AppBottomActions extends StatelessWidget {
  const AppBottomActions({super.key, required this.children, this.flex});

  final List<Widget> children;
  final List<int>? flex;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: AppContent(
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s8, bottom: 10),
          child: Row(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(flex: flex?[i] ?? 1, child: children[i]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
