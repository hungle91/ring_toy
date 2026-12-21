import 'dart:math';

import 'physics_params.dart';
import 'tilt.dart' show Xy;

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

  /// The acceleration that this pulse of the jet at [jetX] gives the point
  /// ([x], [y]), as a vector: [accelerationAt] along [jetDirection].
  Xy pushAt({
    required double x,
    required double y,
    required double jetX,
    required PhysicsParams params,
  }) {
    final acceleration = accelerationAt(x: x, y: y, jetX: jetX, params: params);
    if (acceleration == 0) return (x: 0, y: 0);
    final direction = jetDirection(x: x, y: y, jetX: jetX, params: params);
    return (x: acceleration * direction.x, y: acceleration * direction.y);
  }
}

// How much wider a force zone gets with every unit above its jet, on each
// side.
double _widening(PhysicsParams params) =>
    tan(params.forceZoneHalfAngleDegrees * pi / 180);

/// Half the width of a force zone, [height] units above its jet.
double forceZoneHalfWidth(double height, PhysicsParams params) =>
    params.forceZoneMouthWidth / 2 + height * _widening(params);

/// Strength of a new pulse from [unit], a random number in 0..1.
double pulseStrength(double unit, double spread) =>
    1 + (2 * unit - 1) * spread;

/// How strong an acceleration a pulse of the jet at [jetX] gives the point
/// ([x], [y]), [elapsed] seconds after the pump button was pressed. It points
/// along [jetDirection].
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

/// The direction in which the jet at [jetX] pushes the point ([x], [y]), as a
/// vector of length 1: straight up, or, when the jets fan out, along the line
/// through that point of the cone that the force zone is cut from. That line
/// leans away from the jet, by the half angle of the zone at its edge.
Xy jetDirection({
  required double x,
  required double y,
  required double jetX,
  required PhysicsParams params,
}) {
  final widening = _widening(params);
  if (!params.fanJets || widening == 0) return (x: 0, y: -1);
  // The tip of the cone lies this far under the mouth of the jet.
  final tipDepth = params.forceZoneMouthWidth / 2 / widening;
  final across = x - jetX;
  final up = params.tankHeight - y + tipDepth;
  final length = sqrt(across * across + up * up);
  return (x: across / length, y: -up / length);
}
