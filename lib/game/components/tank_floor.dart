import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';

import '../../ui/tokens.dart';
import '../floor.dart';
import '../physics_params.dart';
import 'body_params.dart';

// Box2D refuses a polygon thinner than this, which two jets on nearly the
// same spot would ask for. A rim is far too wide to fall into the gap.
const _narrowestSlopeWidth = 0.02;

/// The tank floor: a thick box under the tank and, on top of it, the slopes
/// that [floorHeight] gives. It is drawn over the rings and the pegs, so that
/// a sloped floor hides the foot of a peg that stands in it.
class TankFloor extends BodyComponent {
  TankFloor(this.params) : super(renderBody: false, priority: 4);

  final PhysicsParams params;
  final _paint = Paint()..color = AppColors.tankFloor;
  var _slopes = Path();

  @override
  Body createBody() {
    final body = world.createBody(BodyDef());
    _build(body);
    return body;
  }

  /// Gives the floor the slope and the friction that [params] now holds. A
  /// sleeping ring that the floor rises into stays inside it until the ring
  /// is woken.
  void applyParams() {
    for (final shape in body.shapes) {
      shape.destroy();
    }
    _build(body);
  }

  void _build(Body body) {
    final width = params.tankWidth;
    final bottom = params.tankHeight;
    final thickness = params.wallThickness;
    body.createShape(
      Polygon.offsetBox(
        width / 2 + thickness,
        thickness / 2,
        center: Vector2(width / 2, bottom + thickness / 2),
      ),
    );
    _slopes = Path();
    if (params.floorSlopeDegrees > 0) {
      Vector2 top(double x) => Vector2(x, bottom - floorHeight(x, params));
      final corners = floorCornerXs(params);
      _slopes.moveTo(0, bottom);
      for (final x in corners) {
        _slopes.lineTo(x, top(x).y);
      }
      _slopes
        ..lineTo(width, bottom)
        ..close();
      for (var index = 1; index < corners.length; index++) {
        final left = corners[index - 1];
        final right = corners[index];
        if (right - left < _narrowestSlopeWidth) continue;
        // Down into the box under the tank, so that a gentle slope is not a
        // sliver that Box2D refuses.
        body.createShape(
          Polygon([
            Vector2(left, bottom + thickness),
            Vector2(right, bottom + thickness),
            top(right),
            top(left),
          ]),
        );
      }
    }
    applyParamsToBody(body, params, friction: params.floorFriction);
  }

  @override
  void render(Canvas canvas) => canvas.drawPath(_slopes, _paint);
}
