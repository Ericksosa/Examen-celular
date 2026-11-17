import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'tone.dart';

/// Student presence in Modo Aula (DESIGN.md §3 "Semáforo").
enum PresenceStatus {
  /// Green circle with a check: "En la app".
  inApp,

  /// Amber triangle with "!": "Salió un momento".
  away,

  /// Red square with "×": "Fuera de la app".
  out,
}

/// Traffic-light pill: shape + icon + text, never color alone.
class TrafficLightPill extends StatelessWidget {
  const TrafficLightPill({super.key, required this.status});

  final PresenceStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (AppTone tone, String label) = switch (status) {
      PresenceStatus.inApp => (AppTone.success, l10n.presenceInApp),
      PresenceStatus.away => (AppTone.warning, l10n.presenceAway),
      PresenceStatus.out => (AppTone.danger, l10n.presenceOut),
    };
    final t = tone.resolve(context.colors);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: t.container,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12 + 2,
          vertical: AppSpacing.s8,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: AppSizes.iconInline,
              child: CustomPaint(
                painter: _PresenceIconPainter(status, t.content),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Flexible(
              child: Text(
                label,
                style: context.type.label.copyWith(
                  fontSize: 14,
                  color: t.content,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Draws the shape on a 24-unit grid, like the reference SVGs.
class _PresenceIconPainter extends CustomPainter {
  _PresenceIconPainter(this.status, this.color);

  final PresenceStatus status;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 24;
    canvas.scale(s);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    switch (status) {
      case PresenceStatus.inApp:
        canvas.drawCircle(const Offset(12, 12), 9, p);
        canvas.drawPath(
          Path()
            ..moveTo(8, 12)
            ..lineTo(11, 15)
            ..lineTo(16, 9),
          p,
        );
      case PresenceStatus.away:
        canvas.drawPath(
          Path()
            ..moveTo(12, 3)
            ..lineTo(21, 19)
            ..lineTo(3, 19)
            ..close(),
          p,
        );
        canvas.drawLine(const Offset(12, 10), const Offset(12, 14), p);
        canvas.drawLine(const Offset(12, 17), const Offset(12, 17.01), p);
      case PresenceStatus.out:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(4, 4, 16, 16),
            const Radius.circular(3),
          ),
          p,
        );
        canvas.drawLine(const Offset(9, 9), const Offset(15, 15), p);
        canvas.drawLine(const Offset(15, 9), const Offset(9, 15), p);
    }
  }

  @override
  bool shouldRepaint(_PresenceIconPainter old) =>
      old.status != status || old.color != color;
}
