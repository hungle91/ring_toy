import 'dart:ui';

import 'package:flame_forge2d/flame_forge2d.dart';

import '../../ui/plastic.dart';
import '../../ui/tokens.dart';
import '../physics_params.dart';
import '../ring_group.dart';
import 'body_params.dart';

// Tank units.
const _lightWidth = 0.06;
// Close enough to the top to stay in sight above five rings.
const _bandSpacing = 0.25;

/// A peg: a bar standing on the tank floor, with a round top and no friction
/// so that a rim landing on it slides off to one side. It is drawn after the
/// back halves of the rings and before their front halves.
class Peg extends BodyComponent {
  Peg(this.params, this.index, {this.group})
    : super(renderBody: false, priority: 2);

  final PhysicsParams params;

  /// The place of this peg in [PhysicsParams.pegXs].
  final int index;

  /// The only group that this peg takes, whose colour it has. Group B adds
  /// three bands, so that nobody has to tell the colours apart.
  final RingGroup? group;

  Vector2 get _foot => Vector2(params.pegXs[index], params.tankHeight);

  double get _radius => params.pegThickness / 2;

  late final _bar = Path()
    ..addRRect(
      RRect.fromLTRBR(
        -_radius,
        -params.pegHeight,
        _radius,
        _radius,
        Radius.circular(_radius),
      ),
    );

  late final _plastic = Plastic(
    _bar,
    outline: group == RingGroup.b ? _barWithBands() : null,
    base: switch (group) {
      null => AppColors.pegNeutral,
      RingGroup.a => AppColors.ringA,
      RingGroup.b => AppColors.ringB,
    },
    light: _lightWidth,
  );

  Path _barWithBands() {
    final path = Path.from(_bar);
    for (var band = 1; band <= 3; band++) {
      final y = band * _bandSpacing - params.pegHeight;
      path
        ..moveTo(-_radius, y)
        ..lineTo(_radius, y);
    }
    return path;
  }

  @override
  Body createBody() {
    final body = world.createBody(BodyDef(position: _foot));
    body.createShape(
      Capsule(
        center1: Vector2.zero(),
        center2: Vector2(0, _radius - params.pegHeight),
        radius: _radius,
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

  @override
  void render(Canvas canvas) => _plastic.paint(canvas);
}
