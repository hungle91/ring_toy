import 'dart:math';

import 'physics_params.dart';

/// The volume, from 0 to 1, of the tach of a rim that hits a peg or the tank
/// at [speed] units/s.
double tachVolume(double speed, PhysicsParams params) {
  final range = params.tachFullSpeed - params.tachMinSpeed;
  if (range <= 0) return speed > params.tachMinSpeed ? 1 : 0;
  return ((speed - params.tachMinSpeed) / range).clamp(0, 1);
}

/// Picks the tachs to play, so that many hits at once do not make a noise.
class TachLimiter {
  var _sinceLastTach = double.infinity;

  /// The volume of the tach to play for a frame of [step] seconds whose hits
  /// came at [speeds], or null for none.
  double? next(double step, Iterable<double> speeds, PhysicsParams params) {
    _sinceLastTach += step;
    if (speeds.isEmpty || _sinceLastTach < params.tachMinGap) return null;
    final volume = tachVolume(speeds.reduce(max), params);
    if (volume == 0) return null;
    _sinceLastTach = 0;
    return volume;
  }
}
