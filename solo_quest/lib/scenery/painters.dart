import 'dart:math';

import 'package:flutter/widgets.dart';

import 'stage.dart';

typedef Still = void Function(Canvas c, Size s);
typedef Moving = void Function(Canvas c, Size s, double t, int tier);

enum DayLight { day, dawn, sunset, night }

DayLight lightAt(int minute) => minute < 5 * 60 || minute >= 19 * 60 + 30
    ? DayLight.night
    : minute < 7 * 60
    ? DayLight.dawn
    : minute >= 16 * 60 + 45
    ? DayLight.sunset
    : DayLight.day;

/// Three layers: a cached backdrop, a slow moving layer, a cached foreground.
class SceneArt {
  const SceneArt(this.back, this.move, this.front);
  final Still back, front;
  final Moving move;
}

const _ink = Color(0xFF17121F), _white = Color(0xFFFFFFFF);
Paint _f(Color c) => Paint()..color = c;
Paint _line(double w, [Color c = _ink]) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = StrokeCap.round;

/// Scenes are drawn for a 358×179 card and scale by height.
double _k(Size s) => s.height > s.width ? s.width / 358 : s.height / 179;

void cloud(Canvas c, Offset o, double w, Color color) {
  final p = _f(color), h = w * .42;
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(o.dx, o.dy + h * .55, w, h * .45), Radius.circular(h * .25)), p);
  c.drawOval(Rect.fromLTWH(o.dx + w * .02, o.dy + h * .4, w * .36, h * .55), p);
  c.drawOval(Rect.fromLTWH(o.dx + w * .2, o.dy, w * .42, h * .95), p);
  c.drawOval(Rect.fromLTWH(o.dx + w * .5, o.dy + h * .22, w * .36, h * .72), p);
  c.drawOval(Rect.fromLTWH(o.dx + w * .68, o.dy + h * .48, w * .3, h * .5), p);
}

final _spark = Path()
  ..moveTo(0, -1)
  ..quadraticBezierTo(.12, -.12, 1, 0)
  ..quadraticBezierTo(.12, .12, 0, 1)
  ..quadraticBezierTo(-.12, .12, -1, 0)
  ..quadraticBezierTo(-.12, -.12, 0, -1)
  ..close();

void sparkle(Canvas c, double x, double y, double r, Paint p) {
  c.save();
  c.translate(x, y);
  c.scale(r);
  c.drawPath(_spark, p);
  c.restore();
}

final starPath = () {
  final p = Path();
  for (var i = 0; i < 10; i++) {
    final r = i.isEven ? 1.0 : .46, a = -pi / 2 + i * pi / 5;
    i == 0 ? p.moveTo(r * cos(a), r * sin(a)) : p.lineTo(r * cos(a), r * sin(a));
  }
  return p..close();
}();

/// Fixed pseudo-random spots, so nothing jumps between builds.
List<(double, double, double)> _spots(int n, int seed) {
  final r = Random(seed);
  return List.generate(n, (_) => (r.nextDouble(), r.nextDouble(), r.nextDouble()));
}

double _wrap(double v, double from, double to) => from + (v - from) % (to - from);

// --- Cloud Nap --------------------------------------------------------------

void _cloudBack(Canvas c, Size s) {
  c.drawRect(Offset.zero & s, _f(const Color(0xFFBFE4FF)));
  c.drawRect(Rect.fromLTWH(0, s.height * .55, s.width, s.height * .45), _f(const Color(0xFFD9EEFF)));
}

void _cloudMove(Canvas c, Size s, double t, int tier) {
  final k = _k(s), w = s.width, far = tier < 2 ? t : 0.0;
  cloud(c, Offset(_wrap(-6 * k + far * 1.6 * k, -100 * k, w + 20 * k), s.height * .1), 88 * k, const Color(0xCCFFFFFF));
  cloud(c, Offset(_wrap(w - 84 * k + far * 2.4 * k, -110 * k, w + 10 * k), s.height * .06), 80 * k, _white);
  if (tier > 0) return;
  for (final (i, p) in _cloudSpots.indexed) {
    final a = .5 + .5 * sin(t * 1.3 + i * 1.7);
    sparkle(c, p.$1 * w, p.$2 * s.height * .8, (2 + 2.6 * p.$3) * k, _sparkPaint..color = _white.withValues(alpha: .35 + .6 * a));
  }
}

final _sparkPaint = Paint();
final _cloudSpots = _spots(9, 7);

void _cloudFront(Canvas c, Size s) {
  final k = _k(s), h = s.height, w = s.width;
  cloud(c, Offset(-36 * k, h - 66 * k), 150 * k, _white);
  cloud(c, Offset(w * .45, h - 58 * k), 140 * k, _white);
  cloud(c, Offset(w - 78 * k, h - 92 * k), 130 * k, _white);
  c.drawRect(Rect.fromLTWH(0, h - 18 * k, w, 18 * k), _f(_white));
}

// --- Violet Night -----------------------------------------------------------

void _nightBack(Canvas c, Size s) {
  final k = _k(s), w = s.width, h = s.height;
  c.drawRect(Offset.zero & s, _f(const Color(0xFF17123A)));
  c.drawOval(Rect.fromCenter(center: Offset(w / 2, h * .6), width: w * 1.04, height: h * 1.45), _f(const Color(0xFF2A1D63)));
  c.drawOval(Rect.fromCenter(center: Offset(w / 2, h * .6), width: w * .56, height: h * .9), _f(const Color(0xFF3E2684)));
  final m = Offset(w - 48 * k, 30 * k);
  c.drawPath(
    Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: m, radius: 20 * k)),
      Path()..addOval(Rect.fromCircle(center: m + Offset(-9 * k, -5 * k), radius: 18 * k)),
    ),
    _f(const Color(0xFFEFE7FF)),
  );
}

final _stars = _spots(16, 21);

void _nightMove(Canvas c, Size s, double t, int tier) {
  final k = _k(s);
  for (final (i, p) in _stars.indexed) {
    final a = tier > 0 ? .8 : .6 + .4 * sin(t * (.7 + p.$3) + i * 2.1);
    sparkle(c, p.$1 * s.width, p.$2 * s.height * .72, (2.2 + 3.4 * p.$3) * k, _sparkPaint..color = const Color(0xFFE4D6FF).withValues(alpha: a));
  }
  if (tier > 1) return;
  // One shooting star now and then.
  final u = (t % 14) / .9;
  if (u < 1 && t > 1) {
    final o = Offset(s.width * (.2 + .5 * u), s.height * (.08 + .22 * u));
    c.drawLine(o, o - Offset(26 * k, 11 * k), _line(1.6 * k, _white.withValues(alpha: sin(u * pi) * .8)));
  }
}

void _crystal(Canvas c, double x, double base, double h, double k) {
  final w = h * .5;
  final p = Path()
    ..moveTo(x, base)
    ..lineTo(x - w * .08, base - h * .55)
    ..lineTo(x + w * .45, base - h)
    ..lineTo(x + w, base - h * .5)
    ..lineTo(x + w * .92, base)
    ..close();
  c.drawPath(p, _f(const Color(0xFF8B5BF6)));
  c.drawPath(
    Path()
      ..moveTo(x + w * .24, base - 2 * k)
      ..lineTo(x + w * .2, base - h * .5)
      ..lineTo(x + w * .46, base - h * .8),
    _line(3 * k, const Color(0xFFCBB2FF)),
  );
  c.drawPath(p, _line(2 * k));
}

void _nightFront(Canvas c, Size s) {
  final k = _k(s), w = s.width, h = s.height, base = h - 14 * k;
  _crystal(c, 4 * k, base, 48 * k, k);
  _crystal(c, 33 * k, base, 22 * k, k);
  _crystal(c, w - 34 * k, base, 58 * k, k);
  _crystal(c, w - 56 * k, base, 22 * k, k);
  c.drawPath(
    Path()
      ..moveTo(0, h - 14 * k)
      ..quadraticBezierTo(w / 2, h - 28 * k, w, h - 14 * k)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close(),
    _f(const Color(0xFF0E0A21)),
  );
}

// --- Training Garden --------------------------------------------------------

void _gardenBack(Canvas c, Size s) {
  final k = _k(s), w = s.width, h = s.height;
  c.drawRect(Offset.zero & s, _f(const Color(0xFFD5F0E3)));
  c.drawCircle(Offset(52 * k, 40 * k), 24 * k, _f(const Color(0xFFFFF3B7)));
  c.drawPath(
    Path()
      ..moveTo(0, h * .6)
      ..quadraticBezierTo(w * .24, h * .36, w * .5, h * .56)
      ..quadraticBezierTo(w * .74, h * .82, w, h * .5)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close(),
    _f(const Color(0xFFA9D5B5)),
  );
  c.drawPath(
    Path()
      ..moveTo(0, h * .76)
      ..quadraticBezierTo(w * .5, h * .66, w, h * .74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close(),
    _f(const Color(0xFF8BC48D)),
  );
}

final _petals = _spots(8, 3);

void _gardenMove(Canvas c, Size s, double t, int tier) {
  final k = _k(s);
  if (tier < 2) cloud(c, Offset(_wrap(s.width * .62 + t * 1.8 * k, -90 * k, s.width + 10 * k), s.height * .14), 84 * k, const Color(0xB3FFFFFF));
  if (tier > 0) return;
  for (final (i, p) in _petals.indexed) {
    final y = _wrap(p.$2 * s.height + t * (5 + 5 * p.$3) * k, -6, s.height + 6);
    final x = p.$1 * s.width + sin(t * .8 + i) * 9 * k;
    c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 8 * k, height: 5.5 * k), _sparkPaint..color = const Color(0xFFFEB7C7));
  }
}

void _bamboo(Canvas c, double x, double h, double k) {
  final r = Rect.fromLTWH(x, -4, 8 * k, h * .8);
  c.drawRect(r, _f(const Color(0xFF74AC61)));
  c.drawRect(r, _line(1.6 * k));
  for (var y = 26 * k; y < h * .76; y += 30 * k) {
    c.drawLine(Offset(x, y), Offset(x + 8 * k, y), _line(2 * k));
  }
}

void _leaf(Canvas c, Offset o, double dir, double k) {
  final p = Path()
    ..moveTo(o.dx, o.dy)
    ..quadraticBezierTo(o.dx + 12 * k * dir, o.dy - 12 * k, o.dx + 27 * k * dir, o.dy - 3 * k)
    ..quadraticBezierTo(o.dx + 13 * k * dir, o.dy + 4 * k, o.dx, o.dy)
    ..close();
  c.drawPath(p, _f(const Color(0xFF91C57A)));
  c.drawPath(p, _line(1.6 * k));
}

void _gardenFront(Canvas c, Size s) {
  final k = _k(s), w = s.width, h = s.height;
  // Gate
  final g = w - 124 * k, red = _f(const Color(0xFFD66057));
  void bar(Rect r) {
    c.drawRect(r, red);
    c.drawRect(r, _line(2 * k));
  }

  bar(Rect.fromLTWH(g + 14 * k, h * .5, 9 * k, h * .26));
  bar(Rect.fromLTWH(g + 74 * k, h * .5, 9 * k, h * .26));
  bar(Rect.fromLTWH(g + 8 * k, h * .53, 81 * k, 7 * k));
  final top = RRect.fromRectAndRadius(Rect.fromLTWH(g - 2 * k, h * .4, 101 * k, 10 * k), Radius.circular(4 * k));
  c.drawRRect(top, red);
  c.drawRRect(top, _line(2 * k));
  // Pond
  final pond = Rect.fromLTWH(8 * k, h * .78, 104 * k, 24 * k);
  c.drawOval(pond, _f(const Color(0xFFAFE0EE)));
  c.drawOval(pond, _line(2 * k));
  c.drawOval(Rect.fromLTWH(38 * k, h * .82, 24 * k, 8 * k), _f(const Color(0xFF6FB06E)));
  for (final x in [1.0, 18.0]) {
    _bamboo(c, x * k, h * (x > 1 ? .9 : 1), k);
  }
  _bamboo(c, w - 17 * k, h, k);
  _leaf(c, Offset(25 * k, 36 * k), 1, k);
  _leaf(c, Offset(9 * k, 36 * k), -1, k);
  _leaf(c, Offset(w - 16 * k, 40 * k), -1, k);
}

// --- Summit Morning ---------------------------------------------------------

void _peak(Canvas c, double x, double y, double half, double base, double k) {
  final p = Path()
    ..moveTo(x - half, base)
    ..lineTo(x, y)
    ..lineTo(x + half, base)
    ..close();
  c.drawPath(p, _f(const Color(0xFFF0A05A)));
  final snow = (base - y) * .22, sw = half * .22;
  final cap = Path()
    ..moveTo(x, y)
    ..lineTo(x + sw, y + snow)
    ..lineTo(x + sw * .35, y + snow * .78)
    ..lineTo(x - sw * .1, y + snow * 1.15)
    ..lineTo(x - sw * .5, y + snow * .8)
    ..lineTo(x - sw, y + snow)
    ..close();
  c.drawPath(cap, _f(_white));
  c.drawPath(cap, _line(1.6 * k));
  c.drawPath(p, _line(2.2 * k));
}

void _summitBack(Canvas c, Size s) {
  final k = _k(s), w = s.width, h = s.height;
  c.drawRect(Offset.zero & s, _f(const Color(0xFFFFD99E)));
  c.drawRect(Rect.fromLTWH(0, h * .45, w, h * .55), _f(const Color(0xFFFFE8BF)));
  c.drawCircle(Offset(w * .8, h * .36), 34 * k, _f(const Color(0xFFFFF7C9)));
  _peak(c, w * .5, h * .22, 120 * k, h * .94, k);
  _peak(c, w * .15, h * .35, 76 * k, h * .94, k);
  c.drawPath(
    Path()
      ..moveTo(0, h * .72)
      ..quadraticBezierTo(w * .12, h * .84, w * .3, h * .76)
      ..quadraticBezierTo(w * .7, h * .9, w, h * .72)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close(),
    _f(const Color(0xFF5F86C7)),
  );
}

void _summitMove(Canvas c, Size s, double t, int tier) {
  final k = _k(s), w = s.width, far = tier < 2 ? t : 0.0;
  cloud(c, Offset(_wrap(-6 * k + far * 2 * k, -70 * k, w + 10 * k), s.height * .07), 62 * k, _white);
  if (tier > 0) return;
  for (final (i, p) in _cloudSpots.indexed.take(5)) {
    sparkle(c, p.$1 * w, p.$2 * s.height * .5, (1.6 + 2 * p.$3) * k, _sparkPaint..color = _white.withValues(alpha: .4 + .4 * sin(t + i * 2)));
  }
}

void _summitFront(Canvas c, Size s) {
  final k = _k(s), w = s.width, h = s.height;
  cloud(c, Offset(6 * k, h - 84 * k), 84 * k, _white);
  cloud(c, Offset(w * .26, h - 42 * k), 120 * k, _white);
  cloud(c, Offset(w - 128 * k, h - 74 * k), 134 * k, _white);
  c.drawRect(Rect.fromLTWH(w * .3, h - 12 * k, w * .7, 12 * k), _f(_white));
}

// --- Pastel Party -----------------------------------------------------------

void _pastelBack(Canvas c, Size s) {
  final w = s.width, h = s.height;
  c.drawRect(Offset.zero & s, _f(const Color(0xFFE9DEFF)));
  c.drawRect(Rect.fromLTWH(0, h * .5, w, h * .5), _f(const Color(0xFFFFE3EF)));
}

const _party = [Color(0xFFFFCB45), Color(0xFFFF7E9B), Color(0xFFFFFFFF), Color(0xFF6CC7F5)];
final _confetti = _spots(10, 11);

void _pastelMove(Canvas c, Size s, double t, int tier) {
  final k = _k(s), w = s.width, far = tier < 2 ? t : 0.0;
  cloud(c, Offset(_wrap(4 * k + far * 1.8 * k, -100 * k, w + 10 * k), s.height * .1), 84 * k, _white);
  cloud(c, Offset(_wrap(w - 120 * k + far * 2.4 * k, -120 * k, w + 10 * k), s.height * .24), 112 * k, _white);
  if (tier > 0) return;
  for (final (i, p) in _confetti.indexed) {
    final y = _wrap(p.$2 * s.height * .8 + t * (4 + 4 * p.$3) * k, -8, s.height * .8);
    c.save();
    c.translate(p.$1 * w + sin(t * .7 + i) * 6 * k, y);
    c.rotate(t * .6 + i);
    c.scale(4.5 * k);
    c.drawPath(starPath, _sparkPaint..color = _party[i % 4].withValues(alpha: .8));
    c.restore();
  }
}

final _dots = _spots(18, 5);

void _pastelFront(Canvas c, Size s) {
  final k = _k(s), w = s.width, h = s.height;
  c.drawPath(
    Path()
      ..moveTo(0, h * .68)
      ..cubicTo(w * .25, h * .5, w * .55, h * .66, w * .7, h * .76)
      ..cubicTo(w * .85, h * .84, w * .95, h * .7, w, h * .64)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close(),
    _f(const Color(0xFFC9ECD8)),
  );
  c.drawPath(
    Path()
      ..moveTo(0, h * .84)
      ..quadraticBezierTo(w * .5, h * .74, w, h * .84)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close(),
    _f(const Color(0xFFA7DCC0)),
  );
  for (final (i, p) in _dots.indexed) {
    c.drawCircle(Offset(p.$1 * w, h * (.84 + .13 * p.$2)), 3 * k, _f(_party[i % 3]));
  }
}

void _none(Canvas c, Size s) {}
void _noMove(Canvas c, Size s, double t, int tier) {}

const sceneArt = <String, SceneArt>{
  'plain': SceneArt(_none, _noMove, _none),
  'cloud': SceneArt(_cloudBack, _cloudMove, _cloudFront),
  'night': SceneArt(_nightBack, _nightMove, _nightFront),
  'garden': SceneArt(_gardenBack, _gardenMove, _gardenFront),
  'summit': SceneArt(_summitBack, _summitMove, _summitFront),
  'pastel': SceneArt(_pastelBack, _pastelMove, _pastelFront),
};

class StillPainter extends CustomPainter {
  const StillPainter(this.draw, this.id);
  final Still draw;
  final String id;
  @override
  void paint(Canvas c, Size s) => draw(c, s);
  @override
  bool shouldRepaint(StillPainter o) => o.id != id;
}

class MovingPainter extends CustomPainter {
  MovingPainter(this.draw, this.clock) : super(repaint: clock);
  final Moving draw;
  final SceneClock clock;
  @override
  void paint(Canvas c, Size s) => draw(c, s, clock.time, clock.tier);
  @override
  bool shouldRepaint(MovingPainter o) => o.draw != draw;
}

class LightPainter extends CustomPainter {
  const LightPainter(this.light);
  final DayLight light;
  @override
  void paint(Canvas c, Size s) {
    final (a, b) = switch (light) {
      DayLight.dawn => (const Color(0x33FF9DB0), const Color(0x22FFE2A8)),
      DayLight.sunset => (const Color(0x55F0708A), const Color(0x44FFB04A)),
      _ => (const Color(0xA3101538), const Color(0x73201C52)),
    };
    c.drawRect(
      Offset.zero & s,
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [a, b]).createShader(Offset.zero & s),
    );
  }

  @override
  bool shouldRepaint(LightPainter o) => o.light != light;
}

// --- Prayer sky -------------------------------------------------------------

class SkyPalette {
  const SkyPalette(this.top, this.mid, this.low, this.mosque, this.window, this.night);
  final Color top, mid, low, mosque, window;
  final bool night;
}

const _nightSky = SkyPalette(Color(0xFF141237), Color(0xFF251C51), Color(0xFF3B2C6F), Color(0xFF0B091F), Color(0xFFD9BA7A), true);
const _daySkies = {
  'cloud': SkyPalette(Color(0xFF9ED2F7), Color(0xFFC4E4FB), Color(0xFFE5F3FE), Color(0xFF3F6F9F), Color(0xFFE2CA8E), false),
  'night': _nightSky,
  'garden': SkyPalette(Color(0xFFB4DCD1), Color(0xFFD1EBDE), Color(0xFFECF5E4), Color(0xFF2F6A54), Color(0xFFE0C882), false),
  'summit': SkyPalette(Color(0xFF90C0EE), Color(0xFFFFD9A8), Color(0xFFFFE9C4), Color(0xFF8A4F3F), Color(0xFFECC47F), false),
  'pastel': SkyPalette(Color(0xFFB8C3F1), Color(0xFFDCCCF3), Color(0xFFFBDDE9), Color(0xFF56477E), Color(0xFFE6C389), false),
};

/// The sky follows the real prayer times of the day.
SkyPalette prayerSky(String theme, DayLight light) => switch (light) {
  DayLight.night => _nightSky,
  DayLight.dawn => const SkyPalette(Color(0xFF8FA6E0), Color(0xFFE3B7CF), Color(0xFFFFDDBE), Color(0xFF4B4777), Color(0xFFF0CB85), false),
  DayLight.sunset => const SkyPalette(Color(0xFF8C86CC), Color(0xFFF2A48F), Color(0xFFFFD08F), Color(0xFF57406B), Color(0xFFF5C873), false),
  DayLight.day => _daySkies[theme] ?? _daySkies['cloud']!,
};

class MosquePainter extends CustomPainter {
  MosquePainter(this.p, this.clock) : super(repaint: clock);
  final SkyPalette p;
  final SceneClock? clock;

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height, k = w / 390, t = clock?.time ?? 0.0;
    c.drawRect(Offset.zero & s, _f(p.top));
    c.drawRect(Rect.fromLTWH(0, h * .4, w, h), _f(p.mid));
    c.drawRect(Rect.fromLTWH(0, h * .66, w, h), _f(p.low));
    final sun = Offset(w - 72 * k, h * .24);
    if (p.night) {
      for (final (i, x) in _stars.indexed) {
        sparkle(c, x.$1 * w, x.$2 * h * .55, (1.8 + 2.6 * x.$3) * k, _sparkPaint..color = _white.withValues(alpha: .65 + .3 * sin(t * .6 + i)));
      }
      c.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: sun, radius: 22 * k)),
          Path()..addOval(Rect.fromCircle(center: sun + Offset(-9 * k, -5 * k), radius: 20 * k)),
        ),
        _f(const Color(0xFFFDF6DA)),
      );
    } else {
      c.drawCircle(sun, 30 * k, _f(const Color(0xFFFEF3BD)));
    }
    final cl = (p.night ? const Color(0xFFB9B4CC) : _white).withValues(alpha: .6);
    cloud(c, Offset(_wrap(w * .54 + t * 1.6, -90 * k, w), h * .3), 70 * k, cl);
    cloud(c, Offset(_wrap(w * .9 + t * 2.2, -90 * k, w), h * .43), 66 * k, cl);
    // Mosque
    final m = _f(p.mosque), cx = w / 2, base = h * .87;
    c.drawRect(Rect.fromLTRB(0, base, w, h + 1), m);
    final top = h * .52;
    c.drawPath(
      Path()
        ..moveTo(cx - 54 * k, base)
        ..cubicTo(cx - 62 * k, base - 50 * k, cx - 10 * k, base - 52 * k, cx, top)
        ..cubicTo(cx + 10 * k, base - 52 * k, cx + 62 * k, base - 50 * k, cx + 54 * k, base)
        ..close(),
      m,
    );
    for (final d in [-1, 1]) {
      final x = cx + d * 86 * k;
      c.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTRB(x - 16 * k, base - 37 * k, x + 16 * k, base), topLeft: Radius.circular(16 * k), topRight: Radius.circular(16 * k)),
        m,
      );
      c.drawRect(Rect.fromLTRB(min(x, cx), base - 14 * k, max(x, cx), base), m);
      final mx = cx + d * 147 * k;
      c.drawRect(Rect.fromLTRB(mx - 5 * k, base - 58 * k, mx + 5 * k, base), m);
      c.drawPath(
        Path()
          ..moveTo(mx - 6.500 * k, base - 57 * k)
          ..lineTo(mx, base - 74 * k)
          ..lineTo(mx + 6.500 * k, base - 57 * k)
          ..close(),
        m,
      );
    }
    for (final d in [-1, 0, 1]) {
      final x = cx + d * 32 * k;
      c.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTRB(x - 7 * k, h - 29 * k, x + 7 * k, h + 1), topLeft: Radius.circular(7 * k), topRight: Radius.circular(7 * k)),
        _f(p.window),
      );
    }
  }

  @override
  bool shouldRepaint(MosquePainter o) => o.p != p;
}
