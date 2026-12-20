import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';

import '../physics_params.dart';

/// A ring seen from the side: one rigid body made of two rims, with nothing
/// in between.
class Ring extends BodyComponent {
  Ring(this.params, this.spawn);

  final PhysicsParams params;
  final Vector2 spawn;

  @override
  Body createBody() {
    final definition = ShapeDef(
      density: params.ringDensity,
      material: SurfaceMaterial(
        friction: params.friction,
        restitution: params.restitution,
      ),
    );
    final body = world.createBody(
      BodyDef(
        type: BodyType.dynamic,
        position: spawn,
        linearDamping: params.linearDamping,
        angularDamping: params.angularDamping,
      ),
    );
    for (final offset in _rimOffsets) {
      body.createShape(
        Circle(radius: params.rimRadius, center: offset),
        definition,
      );
    }
    return body;
  }

  List<Vector2> get _rimOffsets => [
    Vector2(-params.rimDistance / 2, 0),
    Vector2(params.rimDistance / 2, 0),
  ];

  /// The centers of the two rims, in tank coordinates.
  List<Vector2> get rims => [
    for (final offset in _rimOffsets) body.worldPoint(offset),
  ];

  void reset() {
    body
      ..setTransform(spawn, const Rot.identity())
      ..linearVelocity = Vector2.zero()
      ..angularVelocity = 0
      ..isAwake = true;
  }

  // Temporary: joins the rims so a ring reads as one object until it is drawn
  // properly.
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final half = params.rimDistance / 2;
    canvas.drawLine(Offset(-half, 0), Offset(half, 0), paint);
  }
}
