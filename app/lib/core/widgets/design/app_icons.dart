import 'package:flutter/material.dart';

/// Stroke icons of the reference screens (docs/design/pantallas), drawn from
/// their SVG data on a 24×24 grid: 2 px stroke, round caps and joins
/// (DESIGN.md §2.4). Bundled as code, so they work offline on every platform.
@immutable
class AppIconData {
  const AppIconData(this.shapes);

  /// SVG-like shapes: `p:<path data>`, `c:cx,cy,r`, `r:x,y,w,h,rx`.
  final List<String> shapes;
}

abstract final class AppIcons {
  static const check = AppIconData(['p:M5 12l5 5 9-10']);
  static const chevronRight = AppIconData(['p:M9 6l6 6-6 6']);
  static const chevronLeft = AppIconData(['p:M15 6l-6 6 6 6']);
  static const chevronDown = AppIconData(['p:M6 9l6 6 6-6']);
  static const chevronUp = AppIconData(['p:M6 15l6-6 6 6']);
  static const error = AppIconData(['c:12,12,9', 'p:M12 7v6M12 16.5h.01']);
  static const warning = AppIconData([
    'p:M12 3l9 16H3z',
    'p:M12 10v4M12 17h.01',
  ]);
  static const checkCircle = AppIconData(['c:12,12,9', 'p:M8 12l3 3 5-6']);
  static const crossSquare = AppIconData([
    'r:4,4,16,16,3',
    'p:M9 9l6 6M15 9l-6 6',
  ]);
  static const info = AppIconData(['c:12,12,9', 'p:M12 11v5M12 8h.01']);
  static const book = AppIconData([
    'p:M4 5a2 2 0 0 1 2-2h13v16H6a2 2 0 0 0-2 2z',
    'p:M4 19V5M9 7h6',
  ]);
  static const home = AppIconData([
    'p:M3 11l9-7 9 7v9a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z',
  ]);
  static const groups = AppIconData([
    'c:9,8,3',
    'p:M3 20c0-3.3 2.7-6 6-6s6 2.7 6 6',
    'c:17,9,2.5',
    'p:M16 14.2c2.8.4 5 2.8 5 5.8',
  ]);
  static const document = AppIconData([
    'r:5,3,14,18,2',
    'p:M9 8h6M9 12h6M9 16h4',
  ]);
  static const chart = AppIconData(['p:M4 20V10M10 20V4M16 20v-7M22 20H2']);
  static const plus = AppIconData(['p:M12 5v14M5 12h14']);
  static const more = AppIconData(['c:12,5,1', 'c:12,12,1', 'c:12,19,1']);
  static const download = AppIconData(['p:M12 4v11M7 10l5 5 5-5M5 20h14']);
  static const upload = AppIconData(['p:M12 16V4M7 9l5-5 5 5M5 20h14']);
  static const close = AppIconData(['p:M6 6l12 12M18 6L6 18']);
  static const scan = AppIconData([
    'p:M4 8V5a1 1 0 0 1 1-1h3M16 4h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3M8 20H5a1 1 0 0 1-1-1v-3',
    'p:M7 12h10',
  ]);
  static const search = AppIconData(['c:11,11,7', 'p:M20 20l-4-4']);
  static const print = AppIconData([
    'p:M6 9V3h12v6',
    'r:4,9,16,8,2',
    'p:M7 14h10v7H7z',
  ]);
  static const settings = AppIconData([
    'c:12,12,3',
    'p:M12 2v3M12 19v3M4.2 4.2l2.1 2.1M17.7 17.7l2.1 2.1M2 12h3M19 12h3M4.2 19.8l2.1-2.1M17.7 6.3l2.1-2.1',
  ]);
  static const wifi = AppIconData([
    'p:M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M12 19.5h.01',
  ]);
  static const phone = AppIconData(['r:6,2,12,20,2', 'p:M11 18h2']);
  static const star = AppIconData([
    'p:M12 3l2.8 5.7 6.2.9-4.5 4.4 1 6.2L12 17.3 6.5 20.2l1-6.2L3 9.6l6.2-.9z',
  ]);
  static const flash = AppIconData(['p:M13 2L4 14h7l-1 8 9-12h-7z']);
  static const timer = AppIconData(['c:12,13,8', 'p:M12 9v4l2 2M9 2h6']);
  static const edit = AppIconData([
    'p:M4 20h4L19 9l-4-4L4 16z',
    'p:M13.5 6.5l4 4',
  ]);
  static const trash = AppIconData([
    'p:M4 7h16M10 11v6M14 11v6',
    'p:M6 7l1 13h10l1-13M9 7V4h6v3',
  ]);
  static const copy = AppIconData([
    'r:8,8,12,12,2',
    'p:M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3',
  ]);
  static const archive = AppIconData([
    'r:3,4,18,4,1',
    'p:M5 8v11a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V8M10 12h4',
  ]);
  static const eye = AppIconData([
    'p:M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z',
    'c:12,12,3',
  ]);
  static const image = AppIconData([
    'r:3,4,18,16,2',
    'c:9,10,2',
    'p:M21 16l-5-5-9 9',
  ]);
  static const drag = AppIconData([
    'c:9,6,1',
    'c:15,6,1',
    'c:9,12,1',
    'c:15,12,1',
    'c:9,18,1',
    'c:15,18,1',
  ]);
  static const arrowUp = AppIconData(['p:M12 19V5M6 11l6-6 6 6']);
  static const arrowDown = AppIconData(['p:M12 5v14M6 13l6 6 6-6']);
  static const file = AppIconData([
    'p:M14 3H6a1 1 0 0 0-1 1v16a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V8z',
    'p:M14 3v5h5',
  ]);
  static const cameraOff = AppIconData([
    'p:M3 3l18 18',
    'p:M9 5h6l2 2h3a1 1 0 0 1 1 1v9M18 20H4a1 1 0 0 1-1-1V8a1 1 0 0 1 1-1h2',
    'p:M9.5 10.5a3 3 0 0 0 4 4',
  ]);
}

/// Draws an [AppIconData]. Color and size come from the [IconTheme] unless
/// given.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.strokeWidth = 2,
    this.semanticLabel,
  });

  final AppIconData icon;
  final double? size;
  final Color? color;

  /// In 24-unit space (the navigation uses 1.8).
  final double strokeWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final paint = SizedBox.square(
      dimension: s,
      child: CustomPaint(
        painter: _IconPainter(
          icon,
          color ?? theme.color ?? const Color(0xFF000000),
          strokeWidth,
          s,
        ),
      ),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: paint);
    return Semantics(label: semanticLabel, child: paint);
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.icon, this.color, this.strokeWidth, this.iconSize);

  final AppIconData icon;
  final Color color;
  final double strokeWidth;

  /// The glyph keeps this size and is centered when the parent forces a
  /// bigger box (like Material's Icon).
  final double iconSize;

  static final _cache = <AppIconData, Path>{};

  @override
  void paint(Canvas canvas, Size size) {
    final path = _cache.putIfAbsent(icon, () => _build(icon));
    canvas.save();
    canvas.translate((size.width - iconSize) / 2, (size.height - iconSize) / 2);
    canvas.scale(iconSize / 24);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.iconSize != iconSize;

  static Path _build(AppIconData icon) {
    final path = Path();
    for (final shape in icon.shapes) {
      final kind = shape.substring(0, 2);
      final body = shape.substring(2);
      switch (kind) {
        case 'p:':
          path.addPath(parseSvgPath(body), Offset.zero);
        case 'c:':
          final v = body.split(',').map(double.parse).toList();
          path.addOval(
            Rect.fromCircle(center: Offset(v[0], v[1]), radius: v[2]),
          );
        case 'r:':
          final v = body.split(',').map(double.parse).toList();
          path.addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(v[0], v[1], v[2], v[3]),
              Radius.circular(v.length > 4 ? v[4] : 0),
            ),
          );
      }
    }
    return path;
  }
}

/// Minimal SVG path-data parser (M L H V C S Q A Z, absolute and relative).
Path parseSvgPath(String d) {
  final tokens = RegExp(
    r'[MmLlHhVvCcSsQqAaZz]|-?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?',
  ).allMatches(d).map((m) => m.group(0)!).toList();
  final path = Path();
  var i = 0;
  var cmd = 'M';
  var x = 0.0, y = 0.0, sx = 0.0, sy = 0.0;
  double? lcx, lcy; // last cubic control point
  bool isCmd(String t) => RegExp(r'^[A-Za-z]$').hasMatch(t);
  double n() => double.parse(tokens[i++]);

  while (i < tokens.length) {
    if (isCmd(tokens[i])) cmd = tokens[i++];
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? x : 0.0, oy = rel ? y : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        x = ox + n();
        y = oy + n();
        sx = x;
        sy = y;
        path.moveTo(x, y);
        cmd = rel ? 'l' : 'L'; // implicit lineto after the first pair
        lcx = null;
      case 'L':
        x = ox + n();
        y = oy + n();
        path.lineTo(x, y);
        lcx = null;
      case 'H':
        x = ox + n();
        path.lineTo(x, y);
        lcx = null;
      case 'V':
        y = (rel ? y : 0.0) + n();
        path.lineTo(x, y);
        lcx = null;
      case 'C':
        final x1 = ox + n(), y1 = oy + n();
        final x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, x2, y2, x, y);
        lcx = x2;
        lcy = y2;
      case 'S':
        final x1 = lcx == null ? x : 2 * x - lcx;
        final y1 = lcx == null ? y : 2 * y - lcy!;
        final x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, x2, y2, x, y);
        lcx = x2;
        lcy = y2;
      case 'Q':
        final x1 = ox + n(), y1 = oy + n();
        x = ox + n();
        y = oy + n();
        path.quadraticBezierTo(x1, y1, x, y);
        lcx = null;
      case 'A':
        final rx = n(), ry = n(), rot = n();
        final large = n() != 0, sweep = n() != 0;
        x = ox + n();
        y = oy + n();
        path.arcToPoint(
          Offset(x, y),
          radius: Radius.elliptical(rx, ry),
          rotation: rot,
          largeArc: large,
          clockwise: sweep,
        );
        lcx = null;
      case 'Z':
        path.close();
        x = sx;
        y = sy;
        lcx = null;
    }
  }
  return path;
}
