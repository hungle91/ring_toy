import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart' show Anchor, Component;
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;

import '../services/audio.dart';
import '../services/haptics.dart';
import 'components/body_params.dart';
import 'components/bubbles.dart';
import 'components/peg.dart';
import 'components/ring.dart';
import 'components/tank.dart';
import 'components/tank_floor.dart';
import 'floor.dart';
import 'jet.dart';
import 'modes/game_mode.dart';
import 'peg_detection.dart';
import 'physics_params.dart';
import 'ring_group.dart';
import 'tach.dart';
import 'tilt.dart';

class RingToyGame extends Forge2DGame {
  RingToyGame(
    this.params, {
    Random? random,
    this.showForceZones = false,
    this.audio,
    this.haptics,
    this.mode,
  }) : _random = random ?? Random(),
       super(
         world: Forge2DWorld(
           gravity: Vector2(0, params.gravity),
           definition: WorldDef(hitEventThreshold: params.hitEventThreshold),
           contactEventsDispatcher: _RimHits(),
         ),
       );

  final PhysicsParams params;

  /// Without them the game is silent and does not vibrate.
  final Audio? audio;
  final Haptics? haptics;

  /// The rules of the round. Without one the tilt and the pump buttons always
  /// act and no round starts or ends, as in the physics tests.
  final GameMode? mode;

  /// Outlines where each jet pushes, for tuning the force zones.
  final bool showForceZones;
  final Random _random;
  final List<Ring> rings = [];
  final List<Peg> pegs = [];
  late final tankFloor = TankFloor(params);
  late final bubbles = Bubbles(params);

  /// How many rings are counted: on a peg that takes them for
  /// [PhysicsParams.pegConfirmTime] without a break.
  final countedRings = ValueNotifier(0);
  // Only the rings that are now on a peg that takes them.
  final _secondsOnPeg = <Ring, double>{};
  var _counted = <Ring>{};
  late final _pulses = [for (final _ in params.jetXs) Pulse()];
  var _middlePulse = Pulse();
  // When each held pump button went down, in seconds of [_seconds], by jet
  // index.
  final _heldPumpButtons = <int, double>{};
  // The held pump buttons went down together.
  var _pressedTogether = false;
  var _seconds = 0.0;
  Xy? _accelerometer;
  Xy? _filteredTilt;
  final _tachLimiter = TachLimiter();

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder
      ..anchor = Anchor.topLeft
      ..visibleGameSize = Vector2(params.tankWidth, params.tankHeight);
    final pegGroups = mode?.pegGroups;
    pegs.addAll([
      for (var index = 0; index < params.pegXs.length; index++)
        Peg(params, index, group: pegGroups?[index]),
    ]);
    rings.addAll([
      for (final (index, spot) in _scatterRings(params.ringCount).indexed)
        Ring(
          params,
          index.isEven ? RingGroup.a : RingGroup.b,
          spot,
          groupMatters: pegGroups != null,
        ),
    ]);
    await world.addAll([
      Tank(params),
      if (showForceZones) _ForceZoneOutlines(params),
      ...pegs,
      ...rings,
      tankFloor,
      bubbles,
    ]);
  }

  /// Where each of [count] rings starts: lying flat near the floor and clear
  /// of it, lower than the peg tops and to one side of every peg, so that no
  /// ring starts on a peg.
  List<Vector2> _scatterRings(int count) {
    final halfWidth = params.rimDistance / 2 + params.rimRadius;
    final thickness = 2 * params.rimRadius;
    final pegClearance = halfWidth + params.pegThickness / 2;
    final highest = params.pegTopY + thickness;
    final spots = <Vector2>[];
    for (var ring = 0; ring < count; ring++) {
      late Vector2 spot;
      // shortcut: after 100 draws a ring takes its last spot, even on a peg
      // or on another ring. Upgrade when a layout leaves the rings less room.
      for (var draw = 0; draw < 100; draw++) {
        final x =
            halfWidth +
            _random.nextDouble() * (params.tankWidth - 2 * halfWidth);
        final lowest = lowestLyingRingY(x, params);
        // A floor that a steep slope lifts over the peg tops leaves one y.
        final top = min(highest, lowest);
        spot = Vector2(x, top + _random.nextDouble() * (lowest - top));
        final clearOfPegs = params.pegXs.every(
          (pegX) => (spot.x - pegX).abs() >= pegClearance,
        );
        final clearOfRings = spots.every(
          (other) =>
              (spot.x - other.x).abs() >= 2 * halfWidth ||
              (spot.y - other.y).abs() >= thickness,
        );
        if (clearOfPegs && clearOfRings) break;
      }
      spots.add(spot);
    }
    return spots;
  }

  /// The pump button of a jet of [PhysicsParams.jetXs] went down: starts a
  /// pulse of that jet, and one of the middle jet when every pump button has
  /// now gone down within [PhysicsParams.pressedTogetherWindow].
  void pump(int jetIndex) {
    if (_ignoresPumps) return;
    mode?.pumped();
    audio?.bup();
    haptics?.light();
    _heldPumpButtons[jetIndex] = _seconds;
    final strength = pulseStrength(
      _random.nextDouble(),
      params.pulseStrengthSpread,
    );
    _pulses[jetIndex].press(strength);
    bubbles.burst(params.jetXs[jetIndex]);
    _pressedTogether =
        _heldPumpButtons.length == params.jetXs.length &&
        _heldPumpButtons.values.every(
          (wentDown) => _seconds - wentDown <= params.pressedTogetherWindow,
        );
    if (_pressedTogether) {
      // Kept even while the middle jet is off, so that switching it on finds
      // the pulse.
      _middlePulse.press(strength);
      if (params.middleJet) bubbles.burst(params.middleJetX);
    }
  }

  bool get _ignoresPumps => mode?.ignoresPumps ?? false;

  /// The pump button of a jet of [PhysicsParams.jetXs] was let go.
  void releasePump(int jetIndex) {
    _heldPumpButtons.remove(jetIndex);
    _pressedTogether = false;
  }

  /// The latest reading of the accelerometer along the screen, in m/s²: x to
  /// the right edge of the phone, y to its top edge.
  void setAccelerometer(Xy reading) => _accelerometer = reading;

  /// The accelerometer is no longer read: the gravity points to the tank
  /// floor until the next reading.
  void clearAccelerometer() => _accelerometer = _filteredTilt = null;

  /// Scatters the rings near the floor again, and stops the pulses and their
  /// bubbles.
  void resetRings() {
    for (final (index, spot) in _scatterRings(rings.length).indexed) {
      rings[index].moveTo(spot);
    }
    for (var jet = 0; jet < _pulses.length; jet++) {
      _pulses[jet] = Pulse();
    }
    _middlePulse = Pulse();
    _heldPumpButtons.clear();
    _pressedTogether = false;
    bubbles.clear();
    _secondsOnPeg.clear();
    _counted = {};
    countedRings.value = 0;
  }

  /// Starts the round again: the rings are scattered and the round is ready.
  void restart() {
    resetRings();
    mode?.restart();
  }

  /// Makes the current [params] take effect on the bodies that already exist.
  /// The pulse and force zone numbers are read every frame and need no call.
  void applyParams() {
    for (final body in world.bodies) {
      applyParamsToBody(body, params);
    }
    // After the loop above, which gave the pegs and the floor the friction
    // of the rings.
    for (final peg in pegs) {
      peg.applyParams();
    }
    tankFloor.applyParams();
    // Setting the gravity also wakes every ring, so one that a moved peg
    // landed on is pushed out of it.
    world.gravity = Vector2(0, params.gravity);
  }

  @override
  void update(double dt) {
    final mode = this.mode;
    if (mode?.isPaused ?? false) return;
    final step = min(dt, params.maxTimeStep);
    _setGravity(step);
    if (params.holdToSpray) {
      for (final jetIndex in _heldPumpButtons.keys) {
        _pulses[jetIndex].restart();
      }
      if (_pressedTogether) _middlePulse.restart();
    }
    // Box2D keeps the forces of a step that takes no time, so they would add
    // to those of the next frame. A won round also cuts the pulse that was
    // still pushing.
    if (step > 0 && !_ignoresPumps) _applyJets();
    super.update(step);
    final hits = (world.contactEventsDispatcher as _RimHits).speeds;
    final tach = _tachLimiter.next(step, hits, params);
    if (tach != null) audio?.tach(tach);
    for (final pulse in [..._pulses, _middlePulse]) {
      pulse.advance(step);
    }
    _seconds += step;
    _countRings(step);
    if (mode == null) return;
    mode.update(step, counted: countedRings.value, total: rings.length);
    if (mode.wantsShuffle) resetRings();
    for (final ring in rings) {
      ring.opacity = mode.ringOpacity;
    }
  }

  void _countRings(double step) {
    final pegGroups = mode?.pegGroups;
    for (final ring in rings.where((ring) => ring.isMounted)) {
      final [a, b] = ring.rims;
      final onPeg = params.pegXs.indexed.any((peg) {
        final (index, pegX) = peg;
        return (pegGroups == null || pegGroups[index] == ring.group) &&
            isOnPeg(
              (x: a.x, y: a.y),
              (x: b.x, y: b.y),
              (x: pegX, y: params.tankHeight),
              (x: pegX, y: params.pegTopY),
            );
      });
      if (onPeg) {
        _secondsOnPeg.update(
          ring,
          (seconds) => seconds + step,
          ifAbsent: () => step,
        );
      } else {
        _secondsOnPeg.remove(ring);
      }
    }
    final counted = {
      for (final MapEntry(key: ring, value: seconds) in _secondsOnPeg.entries)
        if (seconds >= params.pegConfirmTime) ring,
    };
    for (final _ in counted.difference(_counted)) {
      audio?.cach();
      haptics?.medium();
    }
    _counted = counted;
    countedRings.value = counted.length;
  }

  void _setGravity(double step) {
    final reading = params.tiltEnabled && !(mode?.holdsGravityDown ?? false)
        ? _accelerometer
        : null;
    _filteredTilt = reading == null
        ? null
        : filterTilt(_filteredTilt, reading, step, params);
    final tilt = _filteredTilt;
    final (:x, :y) = tilt == null
        ? (x: 0.0, y: params.gravity)
        : tankGravity(tilt, params);
    final gravity = world.gravity;
    // Setting the gravity wakes every ring, so an unchanged one is left alone
    // and the rings can sleep.
    if (gravity.x != x || gravity.y != y) world.gravity = Vector2(x, y);
  }

  void _applyJets() {
    // Every jet that pushes now: its x, its pulse and its share of the push.
    final jets = [
      for (final (jet, pulse) in _pulses.indexed)
        (params.jetXs[jet], pulse, 1.0),
      if (params.middleJet)
        (params.middleJetX, _middlePulse, params.middleJetStrength),
    ];
    for (final ring in rings.where((ring) => ring.isMounted)) {
      final rims = ring.rims;
      final rimMass = ring.body.mass / rims.length;
      for (final rim in rims) {
        var pushX = 0.0;
        var pushY = 0.0;
        for (final (jetX, pulse, share) in jets) {
          final push = pulse.pushAt(
            x: rim.x,
            y: rim.y,
            jetX: jetX,
            params: params,
          );
          pushX += share * push.x;
          pushY += share * push.y;
        }
        if (pushX != 0 || pushY != 0) {
          ring.body.applyForce(
            Vector2(pushX * rimMass, pushY * rimMass),
            point: rim,
          );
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

/// Keeps the speed of every hit of a rim on a peg or the tank in the last
/// physics step. Only the rims report hits.
class _RimHits extends ContactEventsDispatcher {
  var speeds = <double>[];

  @override
  void dispatch(ContactEvents contactEvents, SensorEvents sensorEvents) {
    super.dispatch(contactEvents, sensorEvents);
    speeds = [
      for (final hit in contactEvents.hit)
        if (hit.shapeA.userData is! Ring || hit.shapeB.userData is! Ring)
          hit.approachSpeed,
    ];
  }
}

/// Shows where a pulse pushes, over everything else. A tuning tool, so its
/// colour is not a design token.
class _ForceZoneOutlines extends Component {
  _ForceZoneOutlines(this.params) : super(priority: 5);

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
    for (final x in [
      ...params.jetXs,
      if (params.middleJet) params.middleJetX,
    ]) {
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
