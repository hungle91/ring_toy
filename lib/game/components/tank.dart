import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';

import '../../ui/tokens.dart';
import '../physics_params.dart';
import 'body_params.dart';

// Decoration only: faint bands of light that drift sideways through the water
// and come back in from the left. Tank units, and tank units per second.
const _lightBands = [
  (x: 1.0, width: 0.8, speed: 0.2),
  (x: 5.0, width: 1.5, speed: 0.12),
  (x: 9.0, width: 0.5, speed: 0.3),
];
const _bandSlant = 3.0;

/// The four walls, as thick boxes outside the tank so that a rim pressed into
/// a wall is pushed back in. It draws the water, under everything else.
class Tank extends BodyComponent {
  Tank(this.params) : super(renderBody: false);

  final PhysicsParams params;
  var _seconds = 0.0;

  late final _water = Paint()
    ..shader = Gradient.linear(Offset.zero, Offset(0, params.tankHeight), [
      AppColors.waterTop,
      AppColors.waterBottom,
    ]);
  late final _band = Paint()..color = AppColors.waterBand;

  @override
  Body createBody() {
    final width = params.tankWidth;
    final height = params.tankHeight;
    final thickness = params.wallThickness;
    final body = world.createBody(BodyDef());
    void wall(double halfWidth, double halfHeight, double x, double y) =>
        body.createShape(
          Polygon.offsetBox(halfWidth, halfHeight, center: Vector2(x, y)),
        );
    final sideHalfHeight = height / 2 + thickness;
    final endHalfWidth = width / 2 + thickness;
    wall(thickness / 2, sideHalfHeight, -thickness / 2, height / 2);
    wall(thickness / 2, sideHalfHeight, width + thickness / 2, height / 2);
    wall(endHalfWidth, thickness / 2, width / 2, -thickness / 2);
    wall(endHalfWidth, thickness / 2, width / 2, height + thickness / 2);
    applyParamsToBody(body, params);
    return body;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _seconds += dt;
  }

  @override
  void render(Canvas canvas) {
    final width = params.tankWidth;
    final height = params.tankHeight;
    canvas.drawRect(Rect.fromLTWH(0, 0, width, height), _water);
    for (final band in _lightBands) {
      final travel = width + _bandSlant + band.width;
      final left = (band.x + band.speed * _seconds) % travel - band.width;
      canvas.drawPath(
        Path()
          ..moveTo(left, 0)
          ..lineTo(left + band.width, 0)
          ..lineTo(left + band.width - _bandSlant, height)
          ..lineTo(left - _bandSlant, height)
          ..close(),
        _band,
      );
    }
  }
}
