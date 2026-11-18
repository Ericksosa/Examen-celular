import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'app_icons.dart';

/// One big number on the blue header. [highlight] = `azulClaro` (the first
/// number in the reference screens); the others are white.
@immutable
class HeaderStat {
  const HeaderStat({
    required this.value,
    required this.label,
    this.highlight = false,
  });

  final String value;
  final String label;
  final bool highlight;
}

/// Blue header from DESIGN.md §3 (Inicio.dc.html, GrupoDetalle.dc.html):
/// solid `brand` block with bottom radius 22.
///
/// - Main screens (Inicio): [eyebrow] row with [actions], `hero` title,
///   [subtitle] and the numbers as translucent [tiles] (2 columns).
/// - Detail screens ([compact]): back button ([leading]) inline with an
///   `appBarTitle` and the subtitle, then a row of big numbers.
///
/// An optional white [overlapCard] overlaps the bottom edge by 46 px.
class BlueHeader extends StatelessWidget {
  const BlueHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.subtitleIcon,
    this.leading,
    this.actions = const [],
    this.stats = const [],
    this.tiles = false,
    this.overlapCard,
    this.compact = false,
    this.maxContentWidth = AppSizes.mediumContentMax,
  });

  /// The blue fills the width; its content and the card stay centered and
  /// no wider than this (DESIGN.md §5).
  final double maxContentWidth;

  /// Detail layout: `appBarTitle` (22) next to [leading].
  final bool compact;

  final String title;

  /// Small line above the title (the brand).
  final Widget? eyebrow;
  final String? subtitle;

  /// Small icon before the subtitle (the "saved" check on Inicio).
  final AppIconData? subtitleIcon;
  final Widget? leading;
  final List<Widget> actions;
  final List<HeaderStat> stats;

  /// Numbers inside translucent tiles (Inicio) instead of a plain row.
  final bool tiles;

  /// White card that overlaps the bottom edge (use `AppCard(elevated: true)`).
  final Widget? overlapCard;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final topInset = MediaQuery.paddingOf(context).top;
    final overlap = overlapCard == null ? 0.0 : AppSizes.headerOverlap;
    final hPad = compact ? AppSpacing.gutter : 18.0;

    Widget subtitleText() => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (subtitleIcon != null) ...[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: AppIcon(
              subtitleIcon!,
              size: 15,
              strokeWidth: 3,
              color: c.azulClaro,
            ),
          ),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            subtitle!,
            style: t.bodySmall.copyWith(
              fontSize: 13,
              height: 18 / 13,
              color: c.onBrandMuted,
            ),
          ),
        ),
      ],
    );

    final titleText = Semantics(
      header: true,
      child: Text(
        title,
        style: compact
            ? t.appBarTitle.copyWith(
                color: c.onBrand,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.22,
              )
            : t.hero.copyWith(color: c.onBrand),
      ),
    );

    final children = <Widget>[];
    if (compact) {
      children.add(
        Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 1,
                children: [titleText, if (subtitle != null) subtitleText()],
              ),
            ),
            ...actions,
          ],
        ),
      );
    } else {
      if (leading != null || actions.isNotEmpty || eyebrow != null) {
        children.add(
          Row(
            children: [
              ?leading,
              if (eyebrow != null)
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: t.label.copyWith(
                      fontFamily: AppFonts.display,
                      color: c.onBrand,
                    ),
                    child: eyebrow!,
                  ),
                )
              else
                const Spacer(),
              ...actions,
            ],
          ),
        );
      }
      children.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [titleText, if (subtitle != null) subtitleText()],
        ),
      );
    }

    if (stats.isNotEmpty) {
      children.add(
        tiles
            ? _StatTiles(stats: stats)
            : Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Wrap(
                  spacing: 26,
                  runSpacing: AppSpacing.s12,
                  children: [
                    for (final s in stats) _Stat(stat: s, size: 36, gap: 2),
                  ],
                ),
              ),
      );
    }

    final header = DecoratedBox(
      decoration: BoxDecoration(
        color: c.brand,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadii.header),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          hPad,
          topInset + (compact ? 18 : 14),
          hPad,
          (compact ? AppSpacing.s20 : 18) + overlap,
        ),
        child: _Centered(
          maxWidth: maxContentWidth,
          child: IconTheme.merge(
            data: IconThemeData(color: c.onBrand),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: compact ? 14 : AppSpacing.s16,
              children: children,
            ),
          ),
        ),
      ),
    );

    final themed = AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: header,
    );
    if (overlapCard == null) return themed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        themed,
        // _PullUp must be the outer widget: a Padding around it would clip
        // hit testing to its own (shorter) bounds.
        _PullUp(
          amount: overlap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: _Centered(maxWidth: maxContentWidth, child: overlapCard!),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.stat, required this.size, required this.gap});

  final HeaderStat stat;
  final double size;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: gap,
        children: [
          // azulClaro on brand is 4.4:1: only for ≥ 24 px.
          Text(
            stat.value,
            style: t
                .numberOf(size)
                .copyWith(
                  height: 1,
                  color: stat.highlight ? c.azulClaro : c.onBrand,
                ),
          ),
          Text(stat.label, style: t.caption.copyWith(color: c.onBrandMuted)),
        ],
      ),
    );
  }
}

class _StatTiles extends StatelessWidget {
  const _StatTiles({required this.stats});

  final List<HeaderStat> stats;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget tile(HeaderStat s) => DecoratedBox(
      decoration: BoxDecoration(
        color: c.onBrand.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: c.onBrand.withValues(alpha: 0.14),
          width: AppSizes.borderThin,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: SizedBox(
          width: double.infinity,
          child: _Stat(stat: s, size: 32, gap: AppSpacing.s4),
        ),
      ),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < stats.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: tile(stats[i])),
          ],
        ],
      ),
    );
  }
}

/// Draws [child] [amount] px higher than its slot and reports a height
/// reduced by [amount], so the following content does not leave a gap.
/// Hit testing still reaches the raised part of the child.
class _PullUp extends SingleChildRenderObjectWidget {
  const _PullUp({required this.amount, required Widget super.child});

  final double amount;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPullUp(amount);

  @override
  void updateRenderObject(BuildContext context, _RenderPullUp renderObject) {
    renderObject.amount = amount;
  }
}

class _RenderPullUp extends RenderShiftedBox {
  _RenderPullUp(this._amount) : super(null);

  double _amount;
  set amount(double value) {
    if (value == _amount) return;
    _amount = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints.loosen(), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(0, -_amount);
    size = constraints.constrain(
      Size(child.size.width, (child.size.height - _amount).clamp(0, 1e9)),
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.maxWidth, required this.child});

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
