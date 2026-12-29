import 'package:flutter_test/flutter_test.dart';
import 'package:solo_quest/motion/pacer.dart';

/// Feeds perfect vsyncs for [seconds] and counts unique samples.
int run(ScenePacer p, double hz, double seconds, {double jitterMs = 0, int start = 0}) {
  final before = p.samples;
  for (var i = 0; i < hz * seconds; i++) {
    final j = jitterMs == 0 ? 0 : (i.isEven ? jitterMs : -jitterMs);
    p.tick(Duration(microseconds: start + (i * 1e6 / hz + j * 1000).round()));
  }
  return p.samples - before;
}

void main() {
  test('120 Hz: 40 unique samples a second, every third refresh', () {
    final p = ScenePacer(hz: 120);
    expect(run(p, 120, 10), inInclusiveRange(399, 401));
    expect(p.interpolated, 0);
    expect(p.interpolating, isFalse);
  });

  test('80 and 40 Hz divide evenly too', () {
    expect(run(ScenePacer(hz: 80), 80, 10), inInclusiveRange(399, 401));
    expect(run(ScenePacer(hz: 40), 40, 10), inInclusiveRange(399, 401));
  });

  test('60 and 90 Hz: 40 samples plus interpolation between them', () {
    for (final hz in [60.0, 90.0]) {
      final p = ScenePacer(hz: hz);
      expect(run(p, hz, 10), inInclusiveRange(399, 401), reason: '$hz');
      expect(p.interpolating, isTrue);
      expect(p.samples + p.interpolated, (hz * 10).round());
    }
  });

  test('without interpolation 60 and 90 Hz fall back to an even 30', () {
    for (final hz in [60.0, 90.0]) {
      expect(run(ScenePacer(hz: hz, interpolation: false), hz, 10), inInclusiveRange(299, 301), reason: '$hz');
    }
  });

  test('battery saver is 30, reduced motion is still', () {
    for (final hz in [60.0, 90.0, 120.0]) {
      expect(run(ScenePacer(hz: hz, mode: MotionMode.saver), hz, 10), inInclusiveRange(299, 301), reason: '$hz');
      expect(run(ScenePacer(hz: hz, mode: MotionMode.reduced), hz, 10), 0);
    }
  });

  test('vsync jitter does not slip samples', () {
    expect(run(ScenePacer(hz: 120), 120, 10, jitterMs: 1.5), inInclusiveRange(398, 402));
  });

  test('dropped refreshes draw the present once and never replay', () {
    final p = ScenePacer(hz: 120);
    run(p, 120, 1);
    final n = p.samples, t = p.time;
    p.tick(const Duration(milliseconds: 1991));
    p.tick(const Duration(milliseconds: 1992));
    expect(p.samples - n, 1);
    expect(p.time - t, closeTo(1, .03));
  });

  test('time is monotonic and follows the wall clock at every rate', () {
    for (final hz in [60.0, 90.0, 120.0]) {
      final p = ScenePacer(hz: hz);
      var last = -1.0;
      for (var i = 0; i < hz * 5; i++) {
        p.tick(Duration(microseconds: (i * 1e6 / hz).round()));
        expect(p.time, greaterThanOrEqualTo(last));
        last = p.time;
      }
      expect(last, closeTo(5, .06), reason: '$hz');
    }
  });

  test('a pause leaves no catch-up and no jump', () {
    final p = ScenePacer(hz: 120);
    run(p, 120, 2);
    final t = p.time, n = p.samples;
    p.reset(); // hidden for a minute
    p.tick(const Duration(seconds: 62));
    expect(p.samples - n, 1);
    expect(p.time, closeTo(t, .03));
    run(p, 120, 1, start: 62008333);
    expect(p.time - t, closeTo(1, .05));
  });

  test('the governor sheds effects under load and restores them slowly', () {
    final g = QualityGovernor();
    for (var i = 0; i < 45; i++) {
      g.add(workMs: 20, budgetMs: 8.3, dtMs: 20);
    }
    expect(g.tier, 1);
    var ms = 0.0;
    while (g.tier > 0 && ms < 20000) {
      g.add(workMs: 2, budgetMs: 8.3, dtMs: 8.3);
      ms += 8.3;
    }
    expect(ms, greaterThan(5000));
    expect(g.tier, 0);
  });
}
