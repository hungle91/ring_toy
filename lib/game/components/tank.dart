import 'package:flame_forge2d/flame_forge2d.dart';

import '../physics_params.dart';

/// The four walls, as thick boxes outside the tank so that a rim pressed into
/// a wall is pushed back in.
class Tank extends BodyComponent {
  Tank(this.params) : super(renderBody: false);

  final PhysicsParams params;

  @override
  Body createBody() {
    final width = params.tankWidth;
    final height = params.tankHeight;
    final thickness = params.wallThickness;
    final definition = ShapeDef(
      material: SurfaceMaterial(
        friction: params.friction,
        restitution: params.restitution,
      ),
    );
    final body = world.createBody(BodyDef());
    void wall(double halfWidth, double halfHeight, double x, double y) =>
        body.createShape(
          Polygon.offsetBox(halfWidth, halfHeight, center: Vector2(x, y)),
          definition,
        );
    final sideHalfHeight = height / 2 + thickness;
    final endHalfWidth = width / 2 + thickness;
    wall(thickness / 2, sideHalfHeight, -thickness / 2, height / 2);
    wall(thickness / 2, sideHalfHeight, width + thickness / 2, height / 2);
    wall(endHalfWidth, thickness / 2, width / 2, -thickness / 2);
    wall(endHalfWidth, thickness / 2, width / 2, height + thickness / 2);
    return body;
  }
}
