import 'package:flame_forge2d/flame_forge2d.dart';

import '../physics_params.dart';
import 'body_params.dart';

/// A peg: a bar standing on the tank floor, with a round top and no friction
/// so that a rim landing on it slides off to one side.
class Peg extends BodyComponent {
  Peg(this.params, this.index);

  final PhysicsParams params;

  /// The place of this peg in [PhysicsParams.pegXs].
  final int index;

  Vector2 get _foot => Vector2(params.pegXs[index], params.tankHeight);

  @override
  Body createBody() {
    final radius = params.pegThickness / 2;
    final body = world.createBody(BodyDef(position: _foot));
    body.createShape(
      Capsule(
        center1: Vector2.zero(),
        center2: Vector2(0, radius - params.pegHeight),
        radius: radius,
      ),
    );
    applyParamsToBody(body, params, friction: params.pegFriction);
    return body;
  }

  /// Moves the peg to where [PhysicsParams.pegXs] now puts it and sets its
  /// surface again. A sleeping ring that the peg lands on stays inside it
  /// until the ring is woken.
  void applyParams() {
    body.setTransform(_foot, const Rot.identity());
    applyParamsToBody(body, params, friction: params.pegFriction);
  }
}
