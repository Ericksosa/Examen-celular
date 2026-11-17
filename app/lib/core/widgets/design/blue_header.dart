import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../theme/app_theme.dart';

/// One big number on the blue header.
@immutable
class HeaderStat {
  const HeaderStat({required this.value, required this.label});

  final String value;
  final String label;
}

/// Blue header from DESIGN.md §3: solid `brand` block with bottom radius 22,
/// white `hero` title and 2–3 big numbers in `azulClaro`. An optional white
/// action card overlaps its bottom edge by 46 px.
class BlueHeader extends StatelessWidget {
  const BlueHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.stats = const [],
    this.overlapCard,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
  });

  final String title;

  /// Small line above the title (e.g. the date or the brand).
  final Widget? eyebrow;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final List<HeaderStat> stats;

  /// White card that overlaps the bottom edge (use `AppCard(elevated: true)`).
  final Widget? overlapCard;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final topInset = MediaQuery.paddingOf(context).top;
    final overlap = overlapCard == null ? 0.0 : AppSizes.headerOverlap;

    final header = DecoratedBox(
      decoration: BoxDecoration(
        color: c.brand,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadii.header),
        ),
      ),
      child: Padding(
        padding: padding.add(
          EdgeInsets.only(
            top: topInset + AppSpacing.s16,
            bottom: AppSpacing.s24 + overlap,
          ),
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: c.onBrand),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (leading != null || actions.isNotEmpty || eyebrow != null)
                Row(
                  children: [
                    ?leading,
                    if (eyebrow != null)
                      Expanded(
                        child: DefaultTextStyle.merge(
                          style: t.label.copyWith(color: c.onBrandMuted),
                          child: eyebrow!,
                        ),
                      )
                    else
                      const Spacer(),
                    ...actions,
                  ],
                ),
              const SizedBox(height: AppSpacing.s12),
              Semantics(
                header: true,
                child: Text(title, style: t.hero.copyWith(color: c.onBrand)),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(subtitle!, style: t.body.copyWith(color: c.onBrandMuted)),
              ],
              if (stats.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s20),
                Wrap(
                  spacing: AppSpacing.s32,
                  runSpacing: AppSpacing.s12,
                  children: [
                    for (final s in stats)
                      MergeSemantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // azulClaro on brand is 4.4:1: only for ≥ 24 px.
                            Text(
                              s.value,
                              style: t
                                  .numberOf(34)
                                  .copyWith(color: c.azulClaro),
                            ),
                            Text(
                              s.label,
                              style: t.bodySmall.copyWith(
                                color: c.onBrandMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (overlapCard == null) return header;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        // _PullUp must be the outer widget: a Padding around it would clip
        // hit testing to its own (shorter) bounds.
        _PullUp(
          amount: overlap,
          child: Padding(padding: padding, child: overlapCard!),
        ),
      ],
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
