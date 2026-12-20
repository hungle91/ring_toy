import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';

import '../physics_params.dart';
import 'body_params.dart';

/// The two halves that the rings are split into. Only the colour mode gives a
/// group a rule.
enum RingGroup { a, b }

/// A ring seen from the side: one rigid body made of two rims, with nothing
/// in between.
class Ring extends BodyComponent {
  // Temporary colours: they tell the groups apart until the rings are drawn
  // properly.
  Ring(this.params, this.group, this.spawn)
    : super(
        paint: Paint()
          ..color = group == RingGroup.a
              ? const Color(0xFFFF5A5F)
              : const Color(0xFFFFC83D),
      );

  final PhysicsParams params;
  final RingGroup group;
  final Vector2 spawn;

  @override
  Body createBody() {
    final definition = ShapeDef(density: params.ringDensity);
    final body = world.createBody(
      BodyDef(type: BodyType.dynamic, position: spawn),
    );
    for (final offset in _rimOffsets) {
      body.createShape(
        Circle(radius: params.rimRadius, center: offset),
        definition,
      );
    }
    applyParamsToBody(body, params);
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

  /// Puts the ring at [position], lying flat and at rest.
  void moveTo(Vector2 position) {
    body
      ..setTransform(position, const Rot.identity())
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
