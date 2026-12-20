import 'dart:math';

import 'physics_params.dart';

/// A reading of the accelerometer along the screen, in m/s² (x to the right
/// edge of the phone, y to its top edge), or a gravity in the tank.
typedef Xy = ({double x, double y});

// What an accelerometer reads on a phone at rest, in m/s².
const _standardGravity = 9.80665;

/// The low-pass filter of the accelerometer: the [filtered] reading moved
/// towards the new [reading] by a frame of [dt] seconds. Without a [filtered]
/// reading yet, the filter starts at [reading].
Xy filterTilt(Xy? filtered, Xy reading, double dt, PhysicsParams params) {
  final timeConstant = params.tiltFilterTimeConstant;
  if (filtered == null || timeConstant <= 0) return reading;
  final alpha = 1 - exp(-dt / timeConstant);
  return (
    x: filtered.x + alpha * (reading.x - filtered.x),
    y: filtered.y + alpha * (reading.y - filtered.y),
  );
}

/// The gravity in the tank for a [filtered] accelerometer reading: towards
/// the lower edge of the phone, and no stronger than [PhysicsParams.gravity],
/// so that shaking the phone throws no ring.
Xy tankGravity(Xy filtered, PhysicsParams params) {
  // A phone at rest reads the push of the hand that holds it, which points
  // away from the ground. The tank's y points down and the phone's y up.
  var x = -filtered.x / _standardGravity;
  var y = filtered.y / _standardGravity;
  final strength = sqrt(x * x + y * y);
  if (strength > 1) {
    x /= strength;
    y /= strength;
  }
  return (x: x * params.gravity, y: y * params.gravity);
}
