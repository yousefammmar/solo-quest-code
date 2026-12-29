import 'dart:math';

enum MotionMode { balanced, saver, reduced }

/// What to do on one vsync.
enum Frame {
  /// Nothing new to draw.
  skip,

  /// A new unique scene sample.
  sample,

  /// A cheap in-between of the last two samples.
  interpolate,
}

/// Decides, from vsync timestamps alone, when the scene advances.
///
/// Balanced targets a sample every 25 ms. When the display divides evenly
/// (120, 80, 40 Hz) that is every nth refresh. Elsewhere (60, 90 Hz) samples
/// stay at 40 Hz and lightweight transforms are interpolated at display
/// cadence, or, with [interpolation] off, the scene falls back to an even 30.
class ScenePacer {
  ScenePacer({this.mode = MotionMode.balanced, this._hz = 60, this.interpolation = true});

  MotionMode mode;
  bool interpolation;

  /// Set by the quality governor: 1 = normal, 2 = half rate.
  int slowdown = 1;

  double _hz;
  double get hz => _hz;
  set hz(double v) {
    if ((v - _hz).abs() < 1) return;
    _hz = v;
    reset();
  }

  static const target = 40.0;

  bool get _divides {
    final n = _hz / target;
    return n >= .95 && (n - n.roundToDouble()).abs() < .06;
  }

  bool get interpolating => mode == MotionMode.balanced && interpolation && slowdown == 1 && !_divides && _hz > target;

  /// Unique scene samples per second in the current mode.
  double get rate {
    if (mode == MotionMode.reduced) return 0;
    double even(double limit) => _hz / max(1, (_hz / limit - .05).ceil());
    if (mode == MotionMode.saver) return even(30) / slowdown;
    if (interpolating || _divides) return target / slowdown;
    return even(30) / slowdown;
  }

  String get label => switch (mode) {
    MotionMode.reduced => 'still',
    _ => '${rate.round()}${interpolating ? ' + interpolation' : ''}',
  };

  Duration? _last;
  double _bank = 0; // ms since the last sample
  double _from = 0, _to = 0; // scene ms of the last two samples
  double _now = 0;

  int samples = 0, interpolated = 0;

  /// Scene clock in seconds. It is wall time minus suspended time.
  double get time => (interpolating ? _from + (_to - _from) * min(1, _bank / (1000 / rate)) : _to) / 1000;

  /// Call after a pause; the gap is not animated through.
  void reset() {
    _last = null;
    _bank = 0;
  }

  Frame tick(Duration vsync) {
    if (mode == MotionMode.reduced) return Frame.skip;
    final prev = _last;
    _last = vsync;
    if (prev == null) {
      // First frame after start or resume paints the state we stopped at.
      _from = _to = _now;
      samples++;
      return Frame.sample;
    }
    final dt = (vsync - prev).inMicroseconds / 1000;
    if (dt <= 0) return Frame.skip;
    _now += dt;
    _bank += dt;
    final step = 1000 / rate;
    // Half a refresh of slack keeps vsync jitter from slipping a frame.
    final slack = interpolating ? .001 : 500 / _hz;
    if (_bank + slack >= step) {
      // Late frames draw the present once; whole missed steps are dropped.
      _bank -= step;
      if (_bank >= step) _bank %= step;
      _from = _to;
      _to = _now;
      samples++;
      return Frame.sample;
    }
    if (interpolating) {
      interpolated++;
      return Frame.interpolate;
    }
    return Frame.skip;
  }
}

/// Sheds effects under sustained frame pressure and restores them slowly.
class QualityGovernor {
  /// 0 full, 1 no particles/glow, 2 no parallax/interpolation, 3 half rate.
  int tier = 0;
  int _late = 0, _seen = 0;
  double _stable = 0;

  /// Feed one frame. Returns true when [tier] changed.
  bool add({required double workMs, required double budgetMs, required double dtMs}) {
    _seen++;
    if (workMs > budgetMs) _late++;
    _stable = workMs > budgetMs ? 0 : _stable + dtMs;
    if (_seen >= 45) {
      final bad = _late / _seen > .2;
      _seen = _late = 0;
      if (bad && tier < 3) {
        tier++;
        _stable = 0;
        return true;
      }
    }
    if (_stable > 5000 && tier > 0) {
      tier--;
      _stable = 0;
      return true;
    }
    return false;
  }
}
