import 'dart:math';

import 'physics_params.dart';

/// The pulse of one jet. A jet has a single pulse, so pressing again restarts
/// it and the force never stacks.
class Pulse {
  double _elapsed = double.infinity;
  double _strength = 0;

  void press(double strength) {
    _elapsed = 0;
    _strength = strength;
  }

  /// Starts the pulse over at the strength it already has.
  void restart() => _elapsed = 0;

  void advance(double dt) => _elapsed += dt;

  double accelerationAt({
    required double x,
    required double y,
    required double jetX,
    required PhysicsParams params,
  }) => jetAcceleration(
    x: x,
    y: y,
    jetX: jetX,
    elapsed: _elapsed,
    strength: _strength,
    params: params,
  );
}

/// Half the width of a force zone, [height] units above its jet.
double forceZoneHalfWidth(double height, PhysicsParams params) =>
    params.forceZoneMouthWidth / 2 +
    height * tan(params.forceZoneHalfAngleDegrees * pi / 180);

/// Strength of a new pulse from [unit], a random number in 0..1.
double pulseStrength(double unit, double spread) =>
    1 + (2 * unit - 1) * spread;

/// Upward acceleration that a pulse of the jet at [jetX] gives the point
/// ([x], [y]), [elapsed] seconds after the pump button was pressed.
double jetAcceleration({
  required double x,
  required double y,
  required double jetX,
  required double elapsed,
  required double strength,
  required PhysicsParams params,
}) {
  if (elapsed < 0 || elapsed >= params.pulseDuration) return 0;
  final height = params.tankHeight - y;
  if (height < 0 || height >= params.forceZoneRange) return 0;
  if ((x - jetX).abs() > forceZoneHalfWidth(height, params)) return 0;
  return params.pulsePeakAcceleration *
      strength *
      (1 - height / params.forceZoneRange) *
      (1 - elapsed / params.pulseDuration);
}
