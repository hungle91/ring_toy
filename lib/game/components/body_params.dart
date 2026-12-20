import 'package:flame_forge2d/flame_forge2d.dart';

import '../physics_params.dart';

/// Sets the damping and the surface of [body] from [params]: when the body is
/// created, and again whenever the tuning panel changes a value.
void applyParamsToBody(Body body, PhysicsParams params) {
  body
    ..linearDamping = params.linearDamping
    ..angularDamping = params.angularDamping;
  for (final shape in body.shapes) {
    shape
      ..friction = params.friction
      ..restitution = params.restitution;
  }
}
