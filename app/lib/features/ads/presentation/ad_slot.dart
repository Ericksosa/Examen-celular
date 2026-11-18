import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/design_system.dart';
import '../../subscription/domain/entitlements.dart';

/// Banner space of the teacher's main screens (DESIGN.md §3 "Anuncio"):
/// above the navigation bar, never inside exam content, only on the free
/// plan and never in student mode.
///
/// Until AdMob arrives (task 1.13, 🛑) it shows the dashed placeholder of the
/// reference screens in debug builds and nothing in release builds.
class AdSlot extends ConsumerWidget {
  const AdSlot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(entitlementsProvider).isPremium) {
      return const SizedBox.shrink();
    }
    // TODO(fase-1): show the AdMob banner here (task 1.13).
    if (!kDebugMode) return const SizedBox.shrink();
    final l10n = context.l10n;
    final c = context.colors;
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        0,
        AppSpacing.gutter,
        10,
      ),
      child: CustomPaint(
        foregroundPainter: _DashedBorderPainter(c.outline),
        child: SizedBox(
          height: 50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surfaceVariant,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  child: Text(
                    l10n.adLabel,
                    style: t.caption.copyWith(
                      color: c.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Flexible(
                child: Text(
                  l10n.adPlaceholder,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption.copyWith(color: c.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const w = AppSizes.border;
    final rect = (Offset.zero & size).deflate(w / 2);
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(AppRadii.field)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color;
}
