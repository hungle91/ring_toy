import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart' show Component;
import 'package:flame_forge2d/flame_forge2d.dart';

import '../../ui/plastic.dart';
import '../../ui/tokens.dart';
import '../physics_params.dart';
import '../ring_group.dart';
import 'body_params.dart';

// The drawn ring is a flat ellipse as seen from a little above, so it is
// taller than its two rims. Tank units.
const _outerHalfHeight = 0.3;
const _holeHalfHeight = 0.1;
const _lightWidth = 0.05;
const _notchSpacing = 0.25;
// More than the outline sticks out of the ring on the smallest tank.
const _outlineRoom = 0.1;

/// A ring seen from the side: one rigid body made of two rims, with nothing
/// in between. It draws its back half; [front] draws the front half over the
/// pegs, so that a peg looks as if it passes through the ring.
class Ring extends BodyComponent {
  Ring(this.params, this.group, this.spawn, {this.groupMatters = false})
    : super(renderBody: false, priority: 1);

  final PhysicsParams params;
  final RingGroup group;
  final Vector2 spawn;

  /// Whether the group has a rule. Group B then has three notches across its
  /// front half, so that nobody has to tell the colours apart.
  final bool groupMatters;

  late final front = RingFront(this);

  late final ({Color main, Color shade}) _colors = switch (group) {
    RingGroup.a => (main: AppColors.ringA, shade: AppColors.ringAShade),
    RingGroup.b => (main: AppColors.ringB, shade: AppColors.ringBShade),
  };

  late final backHalf = switch (_halfShape(back: true)) {
    (:final fill, :final outline) => Plastic(
      fill,
      outline: outline,
      base: _colors.shade,
    ),
  };

  late final frontHalf = _frontHalf();

  Plastic _frontHalf() {
    final (:fill, :outline) = _halfShape(back: false);
    if (groupMatters && group == RingGroup.b) {
      outline.addPath(_notches(), Offset.zero);
    }
    return Plastic(
      fill,
      outline: outline,
      base: _colors.main,
      shade: _colors.shade,
      light: _lightWidth,
    );
  }

  late final _outer = Rect.fromCenter(
    center: Offset.zero,
    width: params.rimDistance + 2 * params.rimRadius,
    height: 2 * _outerHalfHeight,
  );

  late final _hole = Rect.fromCenter(
    center: Offset.zero,
    width: params.rimDistance - 2 * params.rimRadius,
    height: 2 * _holeHalfHeight,
  );

  /// Three lines from the hole to the outer edge of the front half.
  Path _notches() {
    double edgeY(Rect oval, double x) =>
        oval.height / 2 * sqrt(max(0, 1 - pow(2 * x / oval.width, 2)));
    final path = Path();
    for (final x in [-_notchSpacing, 0.0, _notchSpacing]) {
      path
        ..moveTo(x, edgeY(_hole, x))
        ..lineTo(x, edgeY(_outer, x));
    }
    return path;
  }

  /// One half of the ring lying flat, cut along its long axis. Its outline
  /// leaves out the cut.
  ({Path fill, Path outline}) _halfShape({required bool back}) {
    final outer = _outer;
    final hole = _hole;
    final side = back
        ? Rect.fromLTRB(outer.left, outer.top, outer.right, 0)
        : Rect.fromLTRB(outer.left, 0, outer.right, outer.bottom);
    final band = Path.combine(
      PathOperation.difference,
      Path()..addOval(outer),
      Path()..addOval(hole),
    );
    final start = back ? pi : 0.0;
    return (
      fill: Path.combine(PathOperation.intersect, band, Path()..addRect(side)),
      outline: Path()
        ..addArc(outer, start, pi)
        ..addArc(hole, start, pi),
    );
  }

  @override
  Body createBody() {
    // The rims report their hits, for the tach; see RingToyGame.
    final definition = ShapeDef(
      density: params.ringDensity,
      enableHitEvents: true,
      userData: this,
    );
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

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    world.add(front);
  }

  @override
  void onRemove() {
    front.removeFromParent();
    super.onRemove();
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

  @override
  void render(Canvas canvas) => _paintHalf(canvas, backHalf);

  /// Paints the front half on a canvas in tank coordinates.
  void _renderFront(Canvas canvas) {
    canvas
      ..save()
      ..translate(body.position.x, body.position.y)
      ..rotate(body.angle);
    _paintHalf(canvas, frontHalf);
    canvas.restore();
  }

  /// Paints [half] on a canvas turned with the body. A ring turned half way
  /// round has the same outline, so past a quarter turn it is drawn turned
  /// back by half a turn: the back half then stays the upper one.
  void _paintHalf(Canvas canvas, Plastic half) {
    canvas.save();
    if (cos(body.angle) < 0) canvas.rotate(pi);
    // The paints of a half overlap, so they fade as one layer.
    final fading = opacity < 1;
    if (fading) {
      canvas.saveLayer(
        _outer.inflate(_outlineRoom),
        Paint()..color = Color.fromRGBO(0, 0, 0, opacity),
      );
    }
    half.paint(canvas);
    if (fading) canvas.restore();
    canvas.restore();
  }
}

/// The front half of [ring], drawn after the pegs.
class RingFront extends Component {
  RingFront(this.ring) : super(priority: 3);

  final Ring ring;

  @override
  void render(Canvas canvas) => ring._renderFront(canvas);
}
