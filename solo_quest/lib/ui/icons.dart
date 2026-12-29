import 'dart:math';

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Hand-drawn line icons on a 24 grid: circles are `o cx cy r`, the rest is
/// a small subset of SVG path syntax.
const _art = {
  'home': 'M3.5 11.5 12 4l8.5 7.5 M5.5 10v10h13V10 M10 20v-5.5h4V20',
  'quest': 'M6 3.5h12V21l-6-4.2L6 21z M9.3 9.6l2 2 3.6-3.8',
  'calendar': 'M4 5.5h16v15H4z M4 10h16 M8.3 3v4.2 M15.7 3v4.2 M8 14.4h2.4 M13.6 14.4H16 M8 17.3h2.4',
  'prayer': 'M4 21V11.2L12 3.8l8 7.4V21z M9.2 21v-4.6C9.2 14.7 10.3 13.4 12 12.6c1.7.8 2.8 2.1 2.8 3.8V21',
  'shield': 'M12 2.8c2.6 1.9 5.2 2.7 8 2.8v6.6c0 4.4-3 7.4-8 9.2-5-1.8-8-4.8-8-9.2V5.6c2.8-.1 5.4-.9 8-2.8z M12 7.6l1.4 2.9 3.2.4-2.3 2.2.6 3.2-2.9-1.5-2.9 1.5.6-3.2-2.3-2.2 3.2-.4z',
  'bell': 'M6.2 17V10.8C6.2 7.2 8.7 4.6 12 4.6s5.8 2.6 5.8 6.2V17l1.7 1.6h-15z M12 4.6V3 M10.2 21h3.6',
  'bell_off': 'M6.2 17V10.8C6.2 7.2 8.7 4.6 12 4.6s5.8 2.6 5.8 6.2V17l1.7 1.6h-15z M10.2 21h3.6 M4 3.6l16.5 17.4',
  'pin': 'M12 21.5C8 17.4 5 13.9 5 10.2 5 6.2 8.1 3 12 3s7 3.2 7 7.2c0 3.7-3 7.2-7 11.3z o12 10 2.6',
  'drop': 'M12 3c3.6 4.6 6 7.8 6 11.2a6 6.3 0 0 1-12 0C6 10.8 8.4 7.6 12 3z M9 14.5c.2 1.6 1.2 2.6 2.6 2.9',
  'flame': 'M12.6 2.8c.5 3.4 5.4 5.6 5.4 11.2 0 4-2.7 7-6 7s-6-2.8-6-6.6c0-2.5 1.3-4.1 2.6-5.6.3 1.6 1 2.4 2 2.8-.4-3.4.3-6.400 2-8.800z',
  'cap': 'M12 5 2.5 9.500 12 14l9.500-4.500z M6.500 11.600v4.800c3 2.600 8 2.600 11 0v-4.800 M21.500 9.500v5.500',
  'timer': 'M9.500 2.800h5 M12 2.800v3 M12 13.500V9.500 M12 13.500l2.600 1.600 M18.500 7.300l1.300-1.300 o12 13.500 7.700',
  'book': 'M12 6.500C9.800 4.800 6.500 4.400 3 4.800v13.700c3.500-.4 6.800 0 9 1.700 2.200-1.700 5.500-2.100 9-1.700V4.800c-3.500-.4-6.800 0-9 1.700z M12 6.500v13.700',
  'dumbbell': 'M7 7v10 M17 7v10 M4 9v6 M20 9v6 M7 12h10',
  'plus': 'M12 5v14 M5 12h14',
  'minus': 'M5 12h14',
  'check': 'M5 12.800l4.600 4.500L19 7.500',
  'back': 'M14.500 6 8.500 12l6 6',
  'next': 'M9.500 6l6 6-6 6',
  'gear': 'M4 7h9 M17.500 7H20 M4 17h2.500 M11 17h9 o15.200 7 2.200 o8.800 17 2.200',
  'search': 'M16 16l4.500 4.500 o10.500 10.500 6.500',
  'edit': 'M5 19l1-4.500L16 4.500l3.500 3.500-10 10z M14 6.500l3.500 3.500',
  'trash': 'M4.500 7h15 M9 7V4h6v3 M6.500 7l1 13.500h9l1-13.500',
  'archive': 'M3.500 4.500h17v4.500h-17z M5 9v11h14V9 M10 13h4',
  'undo': 'M8.500 5 4 9.500 8.500 14 M4 9.500h9.500a5.500 5.500 0 0 1 0 11H9',
  'close': 'M6 6l12 12 M18 6 6 18',
  'chart': 'M4 20V10h4v10z M10 20V4h4v16z M16 20v-7h4v7z',
  'heart': 'M12 20C6 15.600 3.500 12.600 3.500 9.200 3.500 6.500 5.500 4.600 8 4.600c1.700 0 3.100.9 4 2.300.9-1.400 2.300-2.300 4-2.300 2.500 0 4.500 1.900 4.500 4.600 0 3.400-2.500 6.400-8.500 10.800z',
  'arrow': 'M4 12h15 M13.500 6.500 19 12l-5.500 5.500',
  'moon': 'M20 14.500A8.500 8.500 0 1 1 9.500 4a7 7 0 0 0 10.500 10.500z',
  'play': 'M7 4.500 19 12 7 19.500z',
};

final _cache = <String, Path>{};

Path iconPath(String name) => _cache[name] ??= parsePath(_art[name] ?? _art['quest']!);

/// Parses M L H V C Q A Z (both cases) plus `o`, the circle shorthand.
Path parsePath(String d) {
  final p = Path();
  final tok = RegExp(r'[A-Za-z]|-?(?:\d+\.\d+|\.\d+|\d+)').allMatches(d).map((m) => m[0]!).toList();
  var i = 0;
  double x = 0, y = 0, sx = 0, sy = 0, cx = 0, cy = 0;
  var cmd = 'M';
  double n() => double.parse(tok[i++]);
  while (i < tok.length) {
    if (RegExp('[A-Za-z]').hasMatch(tok[i])) cmd = tok[i++];
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? x : 0.0, oy = rel ? y : 0.0;
    switch (cmd.toLowerCase()) {
      case 'm':
        x = ox + n();
        y = oy + n();
        sx = x;
        sy = y;
        p.moveTo(x, y);
        cmd = rel ? 'l' : 'L';
      case 'l':
        x = ox + n();
        y = oy + n();
        p.lineTo(x, y);
      case 'h':
        p.lineTo(x = ox + n(), y);
      case 'v':
        p.lineTo(x, y = oy + n());
      case 'c' || 's':
        final a = cmd.toLowerCase() == 's' ? (2 * x - cx, 2 * y - cy) : (ox + n(), oy + n());
        cx = ox + n();
        cy = oy + n();
        x = ox + n();
        y = oy + n();
        p.cubicTo(a.$1, a.$2, cx, cy, x, y);
      case 'a':
        final rx = n(), ry = n(), rot = n(), large = n() == 1, sweep = n() == 1;
        x = ox + n();
        y = oy + n();
        p.arcToPoint(Offset(x, y), radius: Radius.elliptical(rx, ry), rotation: rot, largeArc: large, clockwise: sweep);
      case 'o':
        final a = n(), b = n(), r = n();
        p.addOval(Rect.fromCircle(center: Offset(a, b), radius: r));
      case 'z':
        p.close();
        x = sx;
        y = sy;
        if (i < tok.length && !RegExp('[A-Za-z]').hasMatch(tok[i])) throw FormatException('path: $d');
    }
  }
  return p;
}

class InkIcon extends StatelessWidget {
  const InkIcon(this.name, {super.key, this.size = 24, this.color, this.width = 2, this.fill, this.label});
  final String name;
  final double size, width;
  final Color? color, fill;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final flip = const {'back', 'next', 'arrow', 'undo'}.contains(name) && Directionality.of(context) == TextDirection.rtl;
    final w = CustomPaint(size: Size.square(size), painter: _IconPainter(name, color ?? context.t.ink, width, fill, flip));
    return label == null ? ExcludeSemantics(child: w) : Semantics(label: label, child: w);
  }
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.name, this.color, this.width, this.fill, this.flip);
  final String name;
  final Color color;
  final double width;
  final Color? fill;
  final bool flip;

  @override
  void paint(Canvas c, Size s) {
    final k = min(s.width, s.height) / 24;
    if (flip) {
      c.translate(s.width, 0);
      c.scale(-1, 1);
    }
    c.scale(k);
    final p = iconPath(name);
    if (fill != null) c.drawPath(p, Paint()..color = fill!);
    c.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_IconPainter o) =>
      o.name != name || o.color != color || o.width != width || o.fill != fill || o.flip != flip;
}
