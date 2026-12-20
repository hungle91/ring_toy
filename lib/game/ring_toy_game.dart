import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart' show Anchor, Component;
import 'package:flame_forge2d/flame_forge2d.dart';

import 'components/ring.dart';
import 'components/tank.dart';
import 'jet.dart';
import 'physics_params.dart';

class RingToyGame extends Forge2DGame {
  RingToyGame(this.params, {Random? random})
    : _random = random ?? Random(),
      super(gravity: Vector2(0, params.gravity));

  final PhysicsParams params;
  final Random _random;
  final List<Ring> rings = [];
  late final _pulses = [for (final _ in params.jetXs) Pulse()];
  final _heldJets = <int>{};

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder
      ..anchor = Anchor.topLeft
      ..visibleGameSize = Vector2(params.tankWidth, params.tankHeight);
    rings.addAll([
      for (final spawn in params.ringSpawns)
        Ring(params, Vector2(spawn.x, spawn.y)),
    ]);
    await world.addAll([Tank(params), _ForceZoneOutlines(params), ...rings]);
  }

  /// The pump button of a jet of [PhysicsParams.jetXs] went down: starts a
  /// pulse.
  void pump(int jetIndex) {
    _heldJets.add(jetIndex);
    _pulses[jetIndex].press(
      pulseStrength(_random.nextDouble(), params.pulseStrengthSpread),
    );
  }

  /// The pump button of that jet was let go.
  void release(int jetIndex) => _heldJets.remove(jetIndex);

  /// Puts every ring back where it was spawned and stops the pulses.
  void resetRings() {
    for (final ring in rings) {
      ring.reset();
    }
    for (var jet = 0; jet < _pulses.length; jet++) {
      _pulses[jet] = Pulse();
    }
    _heldJets.clear();
  }

  /// Makes the current [params] take effect on the bodies that already exist.
  /// The pulse and force zone numbers are read every frame and need no call.
  void applyParams() {
    world.gravity = Vector2(0, params.gravity);
    for (final body in world.bodies) {
      body
        ..linearDamping = params.linearDamping
        ..angularDamping = params.angularDamping;
      for (final shape in body.shapes) {
        shape
          ..friction = params.friction
          ..restitution = params.restitution;
      }
    }
  }

  @override
  void update(double dt) {
    final step = min(dt, params.maxTimeStep);
    if (params.holdToSpray) {
      for (final jetIndex in _heldJets) {
        _pulses[jetIndex].restart();
      }
    }
    // Box2D keeps the forces of a step that takes no time, so they would add
    // to those of the next frame.
    if (step > 0) _applyJets();
    super.update(step);
    for (final pulse in _pulses) {
      pulse.advance(step);
    }
  }

  void _applyJets() {
    for (final ring in rings.where((ring) => ring.isMounted)) {
      final rims = ring.rims;
      final rimMass = ring.body.mass / rims.length;
      for (final rim in rims) {
        var acceleration = 0.0;
        for (final (jet, pulse) in _pulses.indexed) {
          acceleration += pulse.accelerationAt(
            x: rim.x,
            y: rim.y,
            jetX: params.jetXs[jet],
            params: params,
          );
        }
        if (acceleration > 0) {
          ring.body.applyForce(Vector2(0, -acceleration * rimMass), point: rim);
        }
      }
    }
  }

  // The native physics world is not garbage collected.
  @override
  void onDispose() {
    world.physicsWorld.destroy();
    super.onDispose();
  }
}

/// Temporary: shows where a pulse pushes, until the water is drawn.
class _ForceZoneOutlines extends Component {
  _ForceZoneOutlines(this.params);

  final PhysicsParams params;
  final _paint = Paint()
    ..style = PaintingStyle.stroke
    ..color = const Color(0x80FFFFFF);

  @override
  void render(Canvas canvas) {
    final floor = params.tankHeight;
    final top = floor - params.forceZoneRange;
    final mouth = forceZoneHalfWidth(0, params);
    final end = forceZoneHalfWidth(params.forceZoneRange, params);
    for (final x in params.jetXs) {
      canvas.drawPath(
        Path()
          ..moveTo(x - mouth, floor)
          ..lineTo(x - end, top)
          ..lineTo(x + end, top)
          ..lineTo(x + mouth, floor),
        _paint,
      );
    }
  }
}
