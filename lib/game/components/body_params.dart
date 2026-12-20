import 'package:flame_forge2d/flame_forge2d.dart';

import '../physics_params.dart';

/// Sets the damping and the surface of [body] from [params]: when the body is
/// created, and again whenever the tuning panel changes a value. A body whose
/// surface is not that of the rings gives its own [friction].
void applyParamsToBody(Body body, PhysicsParams params, {double? friction}) {
  body
    ..linearDamping = params.linearDamping
    ..angularDamping = params.angularDamping;
  for (final shape in body.shapes) {
    shape
      ..friction = friction ?? params.friction
      ..restitution = params.restitution;
  }
}
