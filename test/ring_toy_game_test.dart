import 'dart:math';
import 'dart:typed_data';

import 'package:flame/components.dart' show Component;
import 'package:flame/game.dart';
import 'package:flame_forge2d/flame_forge2d.dart'
    show Body, Capsule, Circle, Rot;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/components/ring.dart';
import 'package:ring_toy/game/components/tank.dart';
import 'package:ring_toy/game/modes/classic_mode.dart';
import 'package:ring_toy/game/modes/color_mode.dart';
import 'package:ring_toy/game/modes/game_mode.dart';
import 'package:ring_toy/game/modes/relax_mode.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/game/ring_group.dart';
import 'package:ring_toy/game/ring_toy_game.dart';
import 'package:ring_toy/services/audio.dart';
import 'package:ring_toy/services/haptics.dart';
import 'package:ring_toy/ui/tokens.dart';

import 'fakes.dart';
import 'game_loading.dart';

const frame = 1 / 60;

final defaults = PhysicsParams();
final lyingY = defaults.lyingRingY;

// Spots for a ring: with both rims in the force zone of the left jet, with
// one rim in it, and at the top of the tank between the pegs.
final onJet = Vector2(defaults.jetXs[0], lyingY);
final halfInZone = Vector2(defaults.jetXs[0] + 1, lyingY);
final atTheTop = Vector2(defaults.tankWidth / 2, 1);
// Lying flat in the gap between the pegs, out of reach of both side jets.
final betweenThePegs = Vector2(defaults.tankWidth / 2, lyingY);
// Lying flat against the left wall, above a floor of any slope.
final byTheWall = Vector2(0.7, lyingY - 1);

/// A random source whose every draw is [value].
class FixedRandom implements Random {
  FixedRandom(this.value);

  final double value;

  @override
  double nextDouble() => value;

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  int nextInt(int max) => throw UnimplementedError();
}

/// A canvas that keeps the radius of every circle drawn on it.
class CircleCanvas implements Canvas {
  final radii = <double>[];

  @override
  void drawCircle(Offset center, double radius, Paint paint) =>
      radii.add(radius);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// A canvas that keeps the colour of the first fill and how many separate
/// lines the outlines are made of.
class OutlineCanvas implements Canvas {
  Color? base;
  var lines = 0;

  @override
  void drawPath(Path path, Paint paint) {
    if (paint.style == PaintingStyle.stroke) {
      lines += path.computeMetrics().length;
    } else {
      base ??= paint.color;
    }
  }

  @override
  Float64List getTransform() => Float64List(16)
    ..[0] = 1
    ..[5] = 1
    ..[10] = 1
    ..[15] = 1;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

OutlineCanvas drawn(void Function(Canvas canvas) render) {
  final canvas = OutlineCanvas();
  render(canvas);
  return canvas;
}

/// The numbers that make the shapes of [body] what they are.
List<Object> geometryOf(Body body) => [
  for (final shape in body.shapes)
    switch (shape.geometry) {
      Circle(:final center, :final radius) => ('circle', center, radius),
      Capsule(:final center1, :final center2, :final radius) => (
        'capsule',
        center1,
        center2,
        radius,
      ),
      final other => fail('unexpected $other'),
    },
];

/// Starts a game. With [rings], it holds one ring lying at each of those
/// spots instead of the scattered ones.
Future<RingToyGame> startGame(
  WidgetTester tester, {
  PhysicsParams? params,
  Random? random,
  List<Vector2>? rings,
  Audio? audio,
  Haptics? haptics,
  GameMode? mode,
}) async {
  params ??= PhysicsParams()
    ..floorSlopeDegrees = 0
    ..floorFriction = 0.3;
  if (rings != null) params.ringCount = rings.length;
  final game = RingToyGame(
    params,
    random: random,
    audio: audio,
    haptics: haptics,
    mode: mode,
  );
  await tester.pumpWidget(GameWidget(key: ObjectKey(game), game: game));
  await pumpUntilLoaded(tester, game);
  if (rings != null) {
    for (final (index, spot) in rings.indexed) {
      game.rings[index].moveTo(spot);
    }
  }
  return game;
}

void run(RingToyGame game, double seconds, {void Function()? eachFrame}) {
  for (var i = 0; i < (seconds / frame).round(); i++) {
    game.update(frame);
    eachFrame?.call();
  }
}

/// The x of every peg that passes between the two rims of [ring].
List<double> pegsThrough(Ring ring) {
  final params = ring.params;
  final [a, b] = ring.rims;
  return [
    for (final pegX in params.pegXs)
      if ((a.x - pegX) * (b.x - pegX) < 0 &&
          a.y + (b.y - a.y) * (pegX - a.x) / (b.x - a.x) >= params.pegTopY)
        pegX,
  ];
}

/// How far the only ring rises in the next two seconds.
double riseOfRing(RingToyGame game) {
  final ring = game.rings.single;
  final restingY = ring.body.position.y;
  var highestY = restingY;
  run(game, 2, eachFrame: () => highestY = min(highestY, ring.body.position.y));
  return restingY - highestY;
}

/// How far pumping the left jet lifts the only ring.
double liftOfRing(RingToyGame game) {
  game.pump(0);
  return riseOfRing(game);
}

/// How long the only ring takes to reach the floor.
double secondsToSink(RingToyGame game) {
  final ring = game.rings.single;
  final restingY = game.params.lyingRingY;
  var seconds = 0.0;
  while (ring.body.position.y < restingY - 0.05 && seconds < 20) {
    game.update(frame);
    seconds += frame;
  }
  return seconds;
}

void main() {
  testWidgets('the tank holds five rings of each group, a peg at every '
      'pegXs and no more than 30 bodies', (tester) async {
    final game = await startGame(tester);
    final params = game.params;

    for (final group in RingGroup.values) {
      expect(game.rings.where((ring) => ring.group == group), hasLength(5));
    }
    for (final (index, ring) in game.rings.indexed) {
      expect(ring.group, index.isEven ? RingGroup.a : RingGroup.b);
    }
    expect([for (final peg in game.pegs) peg.body.position.x], params.pegXs);
    expect(game.world.bodies.length, lessThanOrEqualTo(30));
  });

  testWidgets('the water is drawn first, then the back halves of the rings, '
      'then the pegs, then the front halves of the rings', (tester) async {
    final game = await startGame(tester);
    await tester.pump();
    final order = game.world.children.toList();
    List<int> places(Iterable<Component> components) =>
        [for (final component in components) order.indexOf(component)];
    final water = order.indexWhere((component) => component is Tank);
    final backs = places(game.rings);
    final pegs = places(game.pegs);
    final fronts = places([for (final ring in game.rings) ring.front]);

    expect(fronts, everyElement(isNonNegative));
    expect(water, lessThan(backs.reduce(min)));
    expect(backs.reduce(max), lessThan(pegs.reduce(min)));
    expect(pegs.reduce(max), lessThan(fronts.reduce(min)));
  });

  testWidgets('a ring has the main colour of its group in front and the shade '
      'of its group behind', (tester) async {
    final game = await startGame(tester);
    final colours = {
      RingGroup.a: (AppColors.ringA, AppColors.ringAShade),
      RingGroup.b: (AppColors.ringB, AppColors.ringBShade),
    };

    for (final ring in game.rings) {
      final (main, shade) = colours[ring.group]!;
      expect(ring.frontHalf.base, main);
      expect(ring.backHalf.base, shade);
    }
  });

  testWidgets('every scattering puts the rings near the floor, apart from '
      'each other, and none of them on a peg', (tester) async {
    final game = await startGame(tester, random: Random(1));
    final params = game.params;
    // Box2D keeps positions in single precision.
    const rounding = 1e-4;

    List<double>? previousXs;
    for (var scattering = 0; scattering < 20; scattering++) {
      final xs = [for (final ring in game.rings) ring.body.position.x];
      expect(xs, isNot(previousXs));
      previousXs = xs;

      final rims = [for (final ring in game.rings) ring.rims];
      for (final (index, ring) in game.rings.indexed) {
        expect(pegsThrough(ring), isEmpty);
        expect(ring.body.linearVelocity.length, 0);
        for (final rim in rims[index]) {
          expect(
            rim.x,
            inInclusiveRange(
              params.rimRadius - rounding,
              params.tankWidth - params.rimRadius + rounding,
            ),
          );
          expect(
            rim.y,
            inInclusiveRange(
              params.pegTopY + params.rimRadius,
              lyingY + rounding,
            ),
          );
          for (final other in rims.skip(index + 1).expand((pair) => pair)) {
            expect(
              rim.distanceTo(other),
              greaterThanOrEqualTo(2 * params.rimRadius - rounding),
            );
          }
        }
      }

      run(game, 3);
      for (final ring in game.rings) {
        expect(pegsThrough(ring), isEmpty);
      }
      game.resetRings();
    }
  });

  testWidgets(
    'a ring dropped from the top reaches the floor in 2 to 4 seconds '
    '(spec criterion 7)',
    (tester) async {
      final game = await startGame(tester, rings: [atTheTop]);

      expect(secondsToSink(game), inInclusiveRange(2, 4));
    },
  );

  testWidgets('a ring dropped over a peg slips onto it and slides down to '
      'the floor', (tester) async {
    final params = PhysicsParams()
      ..floorSlopeDegrees = 0
      ..floorFriction = 0.3;
    final pegX = params.pegXs[0];
    final game = await startGame(
      tester,
      params: params,
      rings: [Vector2(pegX + 0.2, 8)],
    );
    final ring = game.rings.single;

    run(game, 8);

    expect(pegsThrough(ring), [pegX]);
    expect(ring.body.position.y, closeTo(lyingY, 0.05));
    // The peg pushed the ring until it fits between the rims.
    final play =
        (params.rimDistance - params.pegThickness) / 2 - params.rimRadius;
    expect((ring.body.position.x - pegX).abs(), lessThan(play + 0.01));
  });

  testWidgets('a ring that lands with a rim on the top of a peg does not '
      'stay there', (tester) async {
    for (final offset in [-0.05, 0.0, 0.05]) {
      final params = PhysicsParams()
        ..floorSlopeDegrees = 0
        ..floorFriction = 0.3;
      final pegX = params.pegXs[0];
      final game = await startGame(
        tester,
        params: params,
        rings: [Vector2(pegX + params.rimDistance / 2 + offset, 8)],
      );

      run(game, 10);

      final touching = params.rimRadius + params.pegThickness / 2;
      for (final rim in game.rings.single.rims) {
        expect(rim.y, closeTo(lyingY, 0.05), reason: 'offset $offset');
        expect(
          (rim.x - pegX).abs(),
          greaterThan(touching - 0.02),
          reason: 'offset $offset',
        );
      }
    }
  });

  testWidgets('no ring that lands flat on the top of a peg stays there', (
    tester,
  ) async {
    final params = PhysicsParams();
    final pegX = params.pegXs[0];
    final game = await startGame(tester, params: params, rings: [atTheTop]);
    final ring = game.rings.single;
    // From a ring centered on the peg to one that just misses it.
    final reach =
        params.rimDistance / 2 + params.rimRadius + params.pegThickness / 2;

    for (final dropY in [8.0, 12.0]) {
      for (var offset = 0.0; offset < reach; offset += 0.0025) {
        ring.moveTo(Vector2(pegX + offset, dropY));
        for (var i = 0; ring.body.isAwake && i < 15 * 60; i++) {
          game.update(frame);
        }

        for (final rim in ring.rims) {
          expect(
            rim.y,
            greaterThan(params.pegTopY + 1),
            reason: 'offset $offset from y = $dropY',
          );
        }
      }
    }
  });

  testWidgets('applyParams leaves the pegs their own friction', (tester) async {
    final game = await startGame(tester);

    game.params.friction = 1;
    game.applyParams();

    for (final peg in game.pegs) {
      // Box2D keeps it in single precision.
      expect(
        peg.body.shapes.single.friction,
        closeTo(game.params.pegFriction, 1e-6),
      );
    }
  });

  testWidgets('a ring that lands standing on end on a peg slides off its '
      'round top', (tester) async {
    final params = PhysicsParams();
    final game = await startGame(tester, params: params, rings: [atTheTop]);
    final ring = game.rings.single;
    // Its lower rim comes down a little off the axis of the peg.
    ring.body.setTransform(
      Vector2(params.pegXs[0] + 0.05, 8),
      Rot.fromAngle(pi / 2),
    );

    run(game, 10);

    for (final rim in ring.rims) {
      expect(rim.y, greaterThan(params.pegTopY + 1));
    }
  });

  testWidgets('five rings dropped over one peg stack one above the other', (
    tester,
  ) async {
    final params = PhysicsParams();
    final pegX = params.pegXs[0];
    const offsets = [0.0, 0.15, -0.15, 0.1, -0.1];
    final game = await startGame(
      tester,
      params: params,
      rings: [
        for (final (index, offset) in offsets.indexed)
          Vector2(pegX + offset, 11 - 2.0 * index),
      ],
    );

    run(game, 15);

    for (final ring in game.rings) {
      expect(pegsThrough(ring), [pegX]);
    }
    final heights = [for (final ring in game.rings) ring.body.position.y]
      ..sort();
    for (var level = 1; level < heights.length; level++) {
      // Two rings lying side by side would be at the same height.
      expect(heights[level] - heights[level - 1], greaterThan(0.1));
    }
  });

  testWidgets('applyParams makes a new gravity and damping take effect on the '
      'rings already in the tank', (tester) async {
    final heavier = await startGame(tester, rings: [atTheTop]);
    heavier.params.gravity = 16;
    heavier.applyParams();
    // Twice the gravity sinks a ring twice as fast as the usual 3.4 seconds.
    expect(secondsToSink(heavier), inInclusiveRange(1.2, 2.2));

    final thicker = await startGame(tester, rings: [atTheTop]);
    thicker.params.linearDamping = 3;
    thicker.applyParams();
    // Twice the drag halves the sinking speed.
    expect(secondsToSink(thicker), inInclusiveRange(5, 8));
  });

  testWidgets('applyParams makes a new restitution take effect', (
    tester,
  ) async {
    final game = await startGame(tester, rings: [atTheTop]);
    final ring = game.rings.single;
    game.params.restitution = 0.9;
    game.applyParams();
    secondsToSink(game);
    final landedY = ring.body.position.y;

    var highestY = landedY;
    run(game, 2, eachFrame: () => highestY = min(highestY, ring.body.position.y));

    // At the starting restitution of 0.2 the ring hops less than 0.1 units.
    expect(landedY - highestY, greaterThan(0.4));
  });

  testWidgets('applyParams makes a new angular damping take effect', (
    tester,
  ) async {
    Future<double> largestTurn(double angularDamping) async {
      final game = await startGame(
        tester,
        random: FixedRandom(0.5),
        rings: [halfInZone],
      );
      final ring = game.rings.single;
      game.params.angularDamping = angularDamping;
      game.applyParams();
      run(game, 1);

      game.pump(0);
      var largest = 0.0;
      run(
        game,
        2,
        eachFrame: () => largest = max(largest, ring.body.angle.abs()),
      );
      return largest;
    }

    expect(await largestTurn(10), lessThan(await largestTurn(0.5) / 2));
  });

  testWidgets('applyParams makes a new friction take effect', (tester) async {
    Future<double> slide(double friction) async {
      // Left of the pegs, with room to slide to the right.
      final game = await startGame(tester, rings: [Vector2(0.8, lyingY)]);
      final ring = game.rings.single;
      game.params.friction = friction;
      game.applyParams();
      run(game, 1);
      final startX = ring.body.position.x;

      ring.body.linearVelocity = Vector2(3, 0);
      run(game, 3);
      return ring.body.position.x - startX;
    }

    expect(await slide(1), lessThan(await slide(0) / 2));
  });

  testWidgets('applyParams moves a peg to its new place and frees a sleeping '
      'ring that the peg lands on', (tester) async {
    final params = PhysicsParams();
    final game = await startGame(
      tester,
      params: params,
      rings: [Vector2(2.6, lyingY)],
    );
    final ring = game.rings.single;
    run(game, 5);
    expect(ring.body.isAwake, isFalse);

    // Onto the left rim of the ring.
    params.tunables.firstWhere((t) => t.name == 'pegXs[0]').write(2);
    game.applyParams();
    run(game, 2);

    expect(game.pegs[0].body.position.x, 2);
    final touching = params.rimRadius + params.pegThickness / 2;
    for (final rim in ring.rims) {
      expect((rim.x - 2).abs(), greaterThan(touching - 0.02));
    }
  });

  testWidgets('a phone tilted to the left makes a sleeping ring drift to the '
      'left wall', (tester) async {
    // Left of the pegs, so that none is in the way.
    final game = await startGame(tester, rings: [Vector2(3, lyingY)]);
    final ring = game.rings.single;
    run(game, 5);
    expect(ring.body.isAwake, isFalse);

    // 30 degrees to the left.
    game.setAccelerometer((x: 4.9, y: 8.5));
    run(game, 0.5);
    expect(game.world.gravity.x, closeTo(-4, 0.1));
    expect(game.world.gravity.y, closeTo(6.93, 0.1));
    run(game, 10);

    expect(ring.body.position.x, lessThan(1));
  });

  testWidgets('the gravity follows the phone through the tilt filter', (
    tester,
  ) async {
    final game = await startGame(tester, rings: [atTheTop]);
    game.setAccelerometer((x: 0, y: 9.80665));
    run(game, frame);
    expect(game.world.gravity.x, 0);

    game.setAccelerometer((x: 9.80665, y: 0));
    run(game, 0.1);

    // One time constant after the phone was laid on its left edge.
    expect(game.world.gravity.x, closeTo(-8 * 0.632, 0.1));
  });

  testWidgets('with tilt turned off the gravity points to the tank floor '
      'however the phone is held', (tester) async {
    final params = PhysicsParams()..tiltEnabled = false;
    final game = await startGame(tester, params: params, rings: [atTheTop]);

    game.setAccelerometer((x: 9.80665, y: -9.80665));
    run(game, 1);

    expect(game.world.gravity, Vector2(0, params.gravity));
  });

  testWidgets('without a reading of the accelerometer the gravity points to '
      'the tank floor', (tester) async {
    final game = await startGame(tester, rings: [atTheTop]);
    game.setAccelerometer((x: 9.80665, y: 0));
    run(game, 1);

    game.clearAccelerometer();
    run(game, frame);

    expect(game.world.gravity, Vector2(0, game.params.gravity));
  });

  testWidgets('a jet pushes from the place that its slider gives it', (
    tester,
  ) async {
    final params = PhysicsParams();
    final game = await startGame(
      tester,
      params: params,
      // Between the pegs, out of reach of both jets.
      rings: [Vector2(5, lyingY)],
    );
    run(game, 1);
    expect(liftOfRing(game), lessThan(0.01));

    params.tunables.firstWhere((t) => t.name == 'jetXs[0]').write(5);

    expect(liftOfRing(game), greaterThan(params.pegHeight));
  });

  testWidgets('holding the pump button sprays on only in hold-to-spray mode', (
    tester,
  ) async {
    Future<double> lift({required bool holdToSpray, required bool held}) async {
      final game = await startGame(
        tester,
        params: PhysicsParams()..holdToSpray = holdToSpray,
        random: FixedRandom(0.5),
        rings: [onJet],
      );
      run(game, 5);
      game.pump(0);
      if (!held) game.releasePump(0);
      return riseOfRing(game);
    }

    final onePulse = await lift(holdToSpray: false, held: false);
    expect(await lift(holdToSpray: false, held: true), closeTo(onePulse, 1e-6));
    expect(await lift(holdToSpray: true, held: false), closeTo(onePulse, 1e-6));
    // The jet of a held button pushes all the way up its 12 units of range.
    expect(await lift(holdToSpray: true, held: true), greaterThan(10));
  });

  testWidgets('the spray of a held button ends once the button is let go', (
    tester,
  ) async {
    final game = await startGame(
      tester,
      params: PhysicsParams()..holdToSpray = true,
      rings: [onJet],
    );
    final ring = game.rings.single;
    run(game, 5);
    final restingY = ring.body.position.y;

    game.pump(0);
    run(game, 0.5);
    game.releasePump(0);
    run(game, 10);

    expect(ring.body.position.y, closeTo(restingY, 0.05));
  });

  testWidgets('a pulse lifts the ring resting on the jet above peg height', (
    tester,
  ) async {
    final game = await startGame(tester, rings: [onJet]);
    run(game, 5);

    expect(liftOfRing(game), greaterThan(game.params.pegHeight));
  });

  testWidgets('a pulse flips the ring that has one rim in the force zone', (
    tester,
  ) async {
    final game = await startGame(tester, rings: [halfInZone]);
    final ring = game.rings.single;
    run(game, 5);

    game.pump(0);
    var largestTurn = 0.0;
    run(
      game,
      2,
      eachFrame: () => largestTurn = max(largestTurn, ring.body.angle.abs()),
    );

    expect(largestTurn, greaterThan(pi / 4));
  });

  testWidgets('a pulse of the left jet leaves a ring on the right jet alone', (
    tester,
  ) async {
    final params = PhysicsParams();
    final game = await startGame(
      tester,
      params: params,
      rings: [Vector2(params.jetXs[1], lyingY)],
    );
    final ring = game.rings.single;
    run(game, 1);
    final resting = ring.body.position.clone();

    game.pump(0);
    run(game, params.pulseDuration);
    expect(ring.body.position.distanceTo(resting), lessThan(0.01));

    game.pump(1);
    run(game, params.pulseDuration);
    expect(ring.body.position.distanceTo(resting), greaterThan(1));
  });

  testWidgets('a frame with no time in it does not strengthen a pulse', (
    tester,
  ) async {
    Future<double> speedAfterOneFrame({required bool emptyFrameFirst}) async {
      final game = await startGame(
        tester,
        random: FixedRandom(0.5),
        rings: [onJet],
      );
      run(game, 5);
      game.pump(0);
      if (emptyFrameFirst) game.update(0);
      game.update(frame);
      return game.rings.single.body.linearVelocity.length;
    }

    expect(
      await speedAfterOneFrame(emptyFrameFirst: true),
      closeTo(await speedAfterOneFrame(emptyFrameFirst: false), 1e-6),
    );
  });

  testWidgets('a frozen frame advances the physics by at most 1/30 second', (
    tester,
  ) async {
    final game = await startGame(tester, rings: [atTheTop]);
    final ring = game.rings.single;
    run(game, 1);
    final before = ring.body.position.y;

    game.update(1);

    // A ring sinks at 5.3 units/s at most.
    expect(ring.body.position.y - before, inExclusiveRange(0, 5.4 / 30));
  });

  testWidgets('resetRings lays the rings down at rest and stops the pulses', (
    tester,
  ) async {
    final game = await startGame(tester, rings: [onJet]);
    final ring = game.rings.single;
    run(game, 5);
    game.pump(0);
    run(game, 0.1);

    game.resetRings();

    expect(ring.body.angle, closeTo(0, 1e-4));
    expect(ring.body.linearVelocity.length, 0);
    expect(ring.body.angularVelocity, 0);

    // Back on the jet, the pulse that was in flight no longer lifts it.
    ring.moveTo(onJet);
    run(game, 0.2);
    expect(ring.body.position.y, closeTo(lyingY, 0.01));
  });

  testWidgets('in 30 seconds of random pumping no rim leaves the tank or '
      'goes through a peg', (tester) async {
    final game = await startGame(tester, random: Random(1));
    final params = game.params;
    final random = Random(7);
    // A rim may sink this far into a wall for a frame before the contact
    // pushes it back: Box2D sweeps a body against the tank only when it moves
    // more than half its smallest radius in one step, and a slower rim that
    // starts the step clear of the wall meets no contact until the next one.
    final give = params.rimRadius / 2;
    final nearest = params.rimRadius - give;
    List<Vector2> rims() => [for (final ring in game.rings) ...ring.rims];

    var before = rims();
    for (var i = 0; i < 30 * 60; i++) {
      if (random.nextDouble() < 0.05) {
        game.pump(random.nextInt(params.jetXs.length));
      }
      game.update(random.nextDouble() < 0.02 ? 0.1 : frame);
      final after = rims();
      for (final (index, rim) in after.indexed) {
        expect(rim.x, inInclusiveRange(nearest, params.tankWidth - nearest));
        expect(rim.y, inInclusiveRange(nearest, params.tankHeight - nearest));
        // A rim changes sides of a peg only by going over its top.
        if (before[index].y > params.pegTopY && rim.y > params.pegTopY) {
          for (final pegX in params.pegXs) {
            expect((rim.x - pegX).sign, (before[index].x - pegX).sign);
          }
        }
      }
      before = after;
    }
  });

  testWidgets('the strength of a pulse follows the random draw, within the '
      'spread', (tester) async {
    Future<double> lift({required double draw, required double spread}) async {
      final game = await startGame(
        tester,
        params: PhysicsParams()..pulseStrengthSpread = spread,
        random: FixedRandom(draw),
        rings: [onJet],
      );
      run(game, 5);
      return liftOfRing(game);
    }

    final weakest = await lift(draw: 0, spread: 0.1);
    final strongest = await lift(draw: 1, spread: 0.1);
    final unspread = await lift(draw: 0, spread: 0);

    expect(unspread, inExclusiveRange(weakest, strongest));
    expect(await lift(draw: 1, spread: 0), closeTo(unspread, 1e-6));
  });

  final confirm = defaults.pegConfirmTime;

  testWidgets('a ring is counted after pegConfirmTime on a peg and uncounted '
      'as soon as it leaves', (tester) async {
    final aroundPeg = Vector2(defaults.pegXs[0], lyingY);
    final game = await startGame(tester, rings: [aroundPeg, onJet]);

    run(game, confirm - frame);
    expect(game.countedRings.value, 0);

    run(game, 2 * frame);
    expect(game.countedRings.value, 1);

    game.rings[0].moveTo(atTheTop);
    game.update(frame);
    expect(game.countedRings.value, 0);
  });

  testWidgets('a ring that leaves the peg starts its pegConfirmTime again', (
    tester,
  ) async {
    final aroundPeg = Vector2(defaults.pegXs[0], lyingY);
    final game = await startGame(tester, rings: [aroundPeg]);

    run(game, 0.2);
    game.rings[0].moveTo(onJet);
    game.update(frame);
    game.rings[0].moveTo(aroundPeg);
    run(game, confirm - frame);
    expect(game.countedRings.value, 0);

    run(game, 2 * frame);
    expect(game.countedRings.value, 1);
  });

  testWidgets('resetRings uncounts every ring', (tester) async {
    final aroundPeg = Vector2(defaults.pegXs[0], lyingY);
    final game = await startGame(tester, rings: [aroundPeg]);
    run(game, 0.5);
    expect(game.countedRings.value, 1);

    game.resetRings();

    expect(game.countedRings.value, 0);
  });

  testWidgets('pumping adds bubbles but no physics body', (tester) async {
    final game = await startGame(tester);
    final bodies = game.world.bodies.length;

    game.pump(0);
    game.pump(1);
    run(game, 0.5);

    expect(game.bubbles.positions, isNotEmpty);
    expect(game.world.bodies.length, bodies);
  });

  testWidgets('a pulse of the left jet sends bubbles up from its mouth that '
      'are gone after 1.5 s', (tester) async {
    final game = await startGame(tester);
    final params = game.params;
    final jetX = params.jetXs[0];

    game.pump(0);
    run(game, 0.2);

    final bubbles = game.bubbles.positions;
    expect(bubbles, hasLength(8));
    for (final bubble in bubbles) {
      expect(
        bubble.x,
        inInclusiveRange(
          jetX - params.forceZoneMouthWidth / 2,
          jetX + params.forceZoneMouthWidth / 2,
        ),
      );
      expect(
        bubble.y,
        inInclusiveRange(params.tankHeight - 2, params.tankHeight - 0.5),
      );
    }

    run(game, 1.3 + frame);
    expect(game.bubbles.positions, isEmpty);
  });

  testWidgets('no more than 100 bubbles rise at once', (tester) async {
    final game = await startGame(tester);

    for (var press = 0; press < 20; press++) {
      game.pump(press % 2);
    }
    run(game, frame);

    expect(game.bubbles.positions, hasLength(100));
  });

  testWidgets('resetRings clears the bubbles', (tester) async {
    final game = await startGame(tester);
    game.pump(0);

    game.resetRings();

    expect(game.bubbles.positions, isEmpty);
  });

  testWidgets('bubbles are drawn 4 to 12 logical pixels wide, however big '
      'the tank is on screen', (tester) async {
    final game = await startGame(tester);
    final params = game.params;
    // The tank fills the height of the default 800 x 600 test screen.
    final pixelsPerUnit = 600 / params.tankHeight;
    game.pump(0);
    run(game, frame);

    final canvas = CircleCanvas();
    game.bubbles.render(canvas);

    expect(canvas.radii, isNotEmpty);
    for (final radius in canvas.radii) {
      expect(
        2 * radius * pixelsPerUnit,
        inInclusiveRange(AppBubble.smallest * 0.4, AppBubble.largest),
      );
    }
  });

  testWidgets('a pump button going down plays one bup and one light '
      'vibration', (tester) async {
    final audio = FakeAudio();
    final haptics = FakeHaptics();
    // Out of reach of both jets, so that no rim hits anything.
    final game = await startGame(
      tester,
      audio: audio,
      haptics: haptics,
      rings: [Vector2(5, lyingY)],
    );
    run(game, 1);
    audio.played.clear();

    game.pump(0);
    run(game, 1);
    game.releasePump(0);

    expect(audio.played, ['bup']);
    expect(haptics.played, ['light']);
  });

  testWidgets('a ring that becomes counted plays one cach and one medium '
      'vibration, and again after it left the peg and came back', (
    tester,
  ) async {
    final audio = FakeAudio();
    final haptics = FakeHaptics();
    final aroundPeg = Vector2(defaults.pegXs[0], lyingY);
    final game = await startGame(
      tester,
      audio: audio,
      haptics: haptics,
      rings: [aroundPeg],
    );
    int caches() => audio.played.where((sound) => sound == 'cach').length;

    run(game, 1);
    expect(caches(), 1);
    expect(haptics.played, ['medium']);

    game.rings[0].moveTo(atTheTop);
    run(game, 1);
    expect(game.countedRings.value, 0);
    expect(caches(), 1);

    game.rings[0].moveTo(aroundPeg);
    run(game, 1);
    expect(caches(), 2);
    expect(haptics.played, ['medium', 'medium']);
  });

  testWidgets('a ring that sinks onto the floor plays a tach, and none once '
      'it lies still', (tester) async {
    final audio = FakeAudio();
    final game = await startGame(tester, audio: audio, rings: [atTheTop]);

    secondsToSink(game);
    run(game, 0.5);
    expect(audio.tachVolumes, isNotEmpty);
    expect(
      audio.tachVolumes,
      everyElement(allOf(greaterThan(0), lessThanOrEqualTo(1))),
    );

    audio.tachVolumes.clear();
    run(game, 2);
    expect(audio.tachVolumes, isEmpty);
  });

  testWidgets('a ring that becomes counted because pegConfirmTime was lowered '
      'plays a cach', (tester) async {
    final audio = FakeAudio();
    final params = PhysicsParams()..pegConfirmTime = 2;
    final game = await startGame(
      tester,
      params: params,
      audio: audio,
      rings: [Vector2(params.pegXs[0], lyingY)],
    );
    run(game, 1);
    expect(game.countedRings.value, 0);

    params.pegConfirmTime = 0.5;
    run(game, frame);

    expect(game.countedRings.value, 1);
    expect(audio.played, contains('cach'));
  });

  testWidgets(
    'a ring lying by a wall slides down a sloped floor onto the jet',
    (tester) async {
      final params = PhysicsParams()
        ..tiltEnabled = false
        ..floorSlopeDegrees = 10
        ..floorFriction = 0;
      final game = await startGame(tester, params: params, rings: [byTheWall]);
      final ring = game.rings.single;

      run(game, 15);

      expect(ring.body.position.x, closeTo(params.jetXs[0], 0.1));
    },
  );

  testWidgets('the friction of the floor holds a ring on a gentle slope', (
    tester,
  ) async {
    final params = PhysicsParams()
      ..tiltEnabled = false
      ..floorSlopeDegrees = 10
      ..floorFriction = 0.3;
    final game = await startGame(tester, params: params, rings: [byTheWall]);
    final ring = game.rings.single;

    run(game, 15);

    expect(params.floorFriction, 0.3);
    expect(ring.body.position.x, closeTo(byTheWall.x, 0.1));
  });

  for (final (pose, x) in [
    ('against a wall', defaults.rimRadius),
    (
      'against the outer side of a peg',
      defaults.pegXs[0] - defaults.pegThickness / 2 - defaults.rimRadius,
    ),
  ]) {
    Future<double> liftOfUprightRing(
      WidgetTester tester,
      double slopeDegrees,
    ) async {
      final params = PhysicsParams()
        ..tiltEnabled = false
        ..floorSlopeDegrees = slopeDegrees
        ..floorFriction = 0;
      final game = await startGame(
        tester,
        params: params,
        random: FixedRandom(0.5),
        rings: [atTheTop],
      );
      game.rings.single.body.setTransform(
        Vector2(x, lyingY - params.rimDistance / 2 - 0.5),
        Rot.fromAngle(pi / 2),
      );
      run(game, 15);
      return liftOfRing(game);
    }

    testWidgets('a ring standing upright $pose is out of reach of the jets on '
        'a flat floor, and slides into a force zone on a sloped one', (
      tester,
    ) async {
      expect(await liftOfUprightRing(tester, 0), lessThan(0.01));
      expect(await liftOfUprightRing(tester, 10), greaterThan(1));
    });
  }

  testWidgets('rings on a peg stay counted on a sloped floor', (tester) async {
    final params = PhysicsParams()
      ..tiltEnabled = false
      ..floorSlopeDegrees = 10
      ..floorFriction = 0;
    final pegX = params.pegXs[0];
    final game = await startGame(
      tester,
      params: params,
      rings: [for (var ring = 0; ring < 5; ring++) Vector2(pegX, 15.0 - ring)],
    );
    run(game, 10);
    expect(game.countedRings.value, 5);

    var fewest = 5;
    run(
      game,
      20,
      eachFrame: () => fewest = min(fewest, game.countedRings.value),
    );

    expect(fewest, 5);
    for (final ring in game.rings) {
      expect(ring.body.isAwake, isFalse);
    }
  });

  testWidgets('applyParams makes a new floor slope take effect, and a slope '
      'of zero makes the floor flat again', (tester) async {
    final params = PhysicsParams()
      ..tiltEnabled = false
      ..floorFriction = 0;
    final game = await startGame(
      tester,
      params: params,
      rings: [Vector2(0.7, lyingY)],
    );
    final ring = game.rings.single;
    run(game, 5);
    expect(ring.body.isAwake, isFalse);
    final slope = params.tunables.firstWhere(
      (t) => t.name == 'floorSlopeDegrees',
    );

    slope.write(10);
    game.applyParams();
    run(game, 15);
    expect(ring.body.position.x, closeTo(params.jetXs[0], 0.1));

    // Under the ridge between the jets, where the sloped floor is highest.
    ring.moveTo(Vector2(params.tankWidth / 2, 12));
    slope.write(0);
    game.applyParams();
    run(game, 10);
    expect(ring.body.position.y, closeTo(lyingY, 0.01));
    for (final rim in ring.rims) {
      expect(rim.y, closeTo(lyingY, 0.01));
    }
  });

  testWidgets('applyParams gives the floor its own friction', (tester) async {
    final game = await startGame(tester);
    game.params
      ..friction = 1
      ..floorFriction = 0.1;

    game.applyParams();

    for (final shape in game.tankFloor.body.shapes) {
      expect(shape.friction, closeTo(0.1, 1e-6));
    }
  });

  testWidgets('every scattering on a sloped floor puts the rings clear of the '
      'floor', (tester) async {
    for (var seed = 0; seed < 20; seed++) {
      final params = PhysicsParams()..floorSlopeDegrees = 20;
      final game = await startGame(
        tester,
        params: params,
        random: Random(seed),
      );
      // tan 20°.
      const slope = 0.36397;
      for (final ring in game.rings) {
        for (final rim in ring.rims) {
          final toNearestJet = params.jetXs
              .map((jetX) => (rim.x - jetX).abs())
              .reduce(min);
          final aboveFloor = params.tankHeight - rim.y - slope * toNearestJet;
          // A rim of radius 0.2 that touches a 20° slope: 0.2 / cos 20°.
          expect(aboveFloor, greaterThanOrEqualTo(0.2128));
        }
      }
    }
  });

  testWidgets('two jets on nearly the same spot leave a sloped floor that '
      'holds a ring', (tester) async {
    final params = PhysicsParams()
      ..tiltEnabled = false
      ..floorSlopeDegrees = 10
      ..jetXs = [3, 3.01];
    final game = await startGame(
      tester,
      params: params,
      rings: [Vector2(3, 12)],
    );

    run(game, 10);

    expect(game.rings.single.body.position.y, closeTo(lyingY, 0.2));
  });

  testWidgets('with the middle jet on, pressing both pump buttons together '
      'lifts a ring that lies between the pegs, and one button does not', (
    tester,
  ) async {
    Future<double> lift({
      required bool middleJet,
      required List<int> buttons,
    }) async {
      final params = PhysicsParams()
        ..tiltEnabled = false
        ..middleJet = middleJet;
      final game = await startGame(
        tester,
        params: params,
        random: FixedRandom(0.5),
        rings: [betweenThePegs],
      );
      run(game, 2);
      buttons.forEach(game.pump);
      return riseOfRing(game);
    }

    expect(await lift(middleJet: true, buttons: [0, 1]), greaterThan(1));
    expect(await lift(middleJet: true, buttons: [1, 0]), greaterThan(1));
    expect(await lift(middleJet: true, buttons: [0]), lessThan(0.01));
    expect(await lift(middleJet: true, buttons: [1]), lessThan(0.01));
    expect(await lift(middleJet: false, buttons: [0, 1]), lessThan(0.01));
  });

  testWidgets('a pump button pressed after the other was let go does not '
      'start the middle jet', (tester) async {
    final params = PhysicsParams()
      ..tiltEnabled = false
      ..middleJet = true;
    final game = await startGame(
      tester,
      params: params,
      random: FixedRandom(0.5),
      rings: [betweenThePegs],
    );
    run(game, 2);

    game
      ..pump(0)
      ..releasePump(0)
      ..pump(1);

    expect(riseOfRing(game), lessThan(0.01));
  });

  testWidgets('pumping one button while a thumb rests on the other does not '
      'start the middle jet', (tester) async {
    Future<double> lift({required double secondsApart}) async {
      final params = PhysicsParams()
        ..tiltEnabled = false
        ..middleJet = true;
      final game = await startGame(
        tester,
        params: params,
        random: FixedRandom(0.5),
        rings: [betweenThePegs],
      );
      run(game, 2);
      game.pump(0);
      run(game, secondsApart);
      game.pump(1);
      return riseOfRing(game);
    }

    expect(await lift(secondsApart: 0.1), greaterThan(1));
    expect(await lift(secondsApart: 0.5), lessThan(0.01));
  });

  testWidgets('a middle jet switched on while both pump buttons are held '
      'sprays at once with hold-to-spray on', (tester) async {
    final params = PhysicsParams()
      ..tiltEnabled = false
      ..holdToSpray = true;
    final game = await startGame(
      tester,
      params: params,
      random: FixedRandom(0.5),
      rings: [betweenThePegs],
    );
    run(game, 2);
    game
      ..pump(0)
      ..pump(1);
    run(game, 1);

    params.middleJet = true;

    expect(riseOfRing(game), greaterThan(1));
  });

  testWidgets('the middle jet pushes as hard as its strength says', (
    tester,
  ) async {
    Future<double> lift(double strength) async {
      final params = PhysicsParams()
        ..tiltEnabled = false
        ..middleJet = true
        ..middleJetStrength = strength;
      final game = await startGame(
        tester,
        params: params,
        random: FixedRandom(0.5),
        rings: [betweenThePegs],
      );
      run(game, 2);
      game
        ..pump(0)
        ..pump(1);
      return riseOfRing(game);
    }

    expect(await lift(0), lessThan(0.01));
    expect(await lift(1), greaterThan(2 * await lift(0.5)));
  });

  testWidgets('while both pump buttons are held with hold-to-spray on, the '
      'middle jet keeps spraying', (tester) async {
    Future<double> lift({required bool holdToSpray}) async {
      final params = PhysicsParams()
        ..tiltEnabled = false
        ..middleJet = true
        ..holdToSpray = holdToSpray;
      final game = await startGame(
        tester,
        params: params,
        random: FixedRandom(0.5),
        rings: [betweenThePegs],
      );
      run(game, 2);
      game
        ..pump(0)
        ..pump(1);
      return riseOfRing(game);
    }

    expect(
      await lift(holdToSpray: true),
      greaterThan(1.5 * await lift(holdToSpray: false)),
    );
  });

  testWidgets('resetRings stops the pulse of the middle jet', (tester) async {
    final params = PhysicsParams()
      ..floorSlopeDegrees = 0
      ..floorFriction = 0.3
      ..tiltEnabled = false
      ..middleJet = true
      ..ringCount = 1;
    final game = await startGame(tester, params: params);
    game
      ..pump(0)
      ..pump(1);

    game.resetRings();
    game.rings.single.moveTo(betweenThePegs);

    expect(riseOfRing(game), lessThan(0.01));
  });

  testWidgets('the middle jet sends up bubbles of its own when it is pumped', (
    tester,
  ) async {
    final params = PhysicsParams()..middleJet = true;
    final game = await startGame(tester, params: params);
    bool fromTheMiddle() => game.bubbles.positions.any(
      (bubble) => (bubble.x - params.middleJetX).abs() < 1,
    );

    game.pump(0);
    run(game, frame);
    expect(fromTheMiddle(), isFalse);

    game.pump(1);
    run(game, frame);
    expect(fromTheMiddle(), isTrue);
  });

  testWidgets('fanned jets and the middle jet get a ring out of the gap '
      'between the pegs, which straight jets cannot', (tester) async {
    Future<bool> leavesTheGap({required bool fan}) async {
      final params = PhysicsParams()
        ..tiltEnabled = false
        ..floorSlopeDegrees = 10
        ..floorFriction = 0
        ..middleJet = true
        ..fanJets = fan;
      final game = await startGame(
        tester,
        params: params,
        random: Random(1),
        rings: [Vector2(4.9, 12)],
      );
      final ring = game.rings.single;
      run(game, 8);
      expect(pegsThrough(ring), isEmpty);
      expect(ring.body.position.x, inExclusiveRange(4, 6));

      for (var press = 0; press < 40; press++) {
        game
          ..pump(0)
          ..pump(1)
          ..releasePump(0)
          ..releasePump(1);
        run(game, 0.6);
        final x = ring.body.position.x;
        if (pegsThrough(ring).isNotEmpty || x < 4 || x > 6) return true;
      }
      return false;
    }

    expect(await leavesTheGap(fan: false), isFalse);
    expect(await leavesTheGap(fan: true), isTrue);
  });

  testWidgets('a fanned jet pushes a ring beside it away from the jet, and a '
      'straight jet does not', (tester) async {
    Future<double> drift({required bool fan}) async {
      final params = PhysicsParams()
        ..tiltEnabled = false
        ..fanJets = fan;
      // Both rims in the force zone, to the right of the jet.
      final start = Vector2(params.jetXs[0] + 0.3, lyingY);
      final game = await startGame(
        tester,
        params: params,
        random: FixedRandom(0.5),
        rings: [start],
      );
      final ring = game.rings.single;
      run(game, 2);
      game.pump(0);
      // While the ring is still on its way up, clear of the floor.
      run(game, 0.5);
      return ring.body.position.x - start.x;
    }

    expect(await drift(fan: false), closeTo(0, 0.01));
    expect(await drift(fan: true), greaterThan(0.2));
  });

  group('in the colour mode', () {
    final leftPeg = Vector2(defaults.pegXs[0], lyingY);
    final rightPeg = Vector2(defaults.pegXs[1], lyingY);

    testWidgets('a ring counts only on the peg of its colour, and makes no '
        'sound on the other one', (tester) async {
      final audio = FakeAudio();
      final haptics = FakeHaptics();
      final game = await startGame(
        tester,
        audio: audio,
        haptics: haptics,
        // The first ring is of group A, the second of group B.
        rings: [rightPeg, leftPeg],
        mode: ColorMode(),
      );
      run(game, 1);

      expect(pegsThrough(game.rings[0]), [defaults.pegXs[1]]);
      expect(pegsThrough(game.rings[1]), [defaults.pegXs[0]]);
      expect(game.countedRings.value, 0);
      expect(audio.played, isNot(contains('cach')));
      expect(haptics.played, isEmpty);

      game.rings[0].moveTo(leftPeg);
      game.rings[1].moveTo(rightPeg);
      run(game, 1);

      expect(game.countedRings.value, 2);
      expect(audio.played.where((sound) => sound == 'cach'), hasLength(2));
    });

    /// Plays a round in which every ring lies on a peg, five on each: those
    /// of group A on the left one, but for the first [swapped] of each group.
    Future<(RingToyGame, ColorMode)> stack(
      WidgetTester tester, {
      required int swapped,
    }) async {
      final mode = ColorMode();
      final game = await startGame(
        tester,
        rings: [
          for (var index = 0; index < 10; index++)
            Vector2(
              defaults.pegXs[index ~/ 2 < swapped ? 1 - index % 2 : index % 2],
              15.0 - index ~/ 2,
            ),
        ],
        mode: mode,
      );
      mode.pumped();
      run(game, 3);
      return (game, mode);
    }

    testWidgets('the round finishes with five rings of its colour on each '
        'peg', (tester) async {
      final (game, mode) = await stack(tester, swapped: 0);

      expect(game.countedRings.value, 10);
      expect(mode.state.value, RoundState.finished);
    });

    testWidgets('the round goes on while a ring is on the wrong peg', (
      tester,
    ) async {
      final (game, mode) = await stack(tester, swapped: 1);

      expect(game.countedRings.value, 8);
      expect(mode.state.value, RoundState.playing);
    });
  });

  testWidgets('only the colour mode gives the pegs the colours of the groups, '
      'and three more lines to the peg and the rings of group B', (
    tester,
  ) async {
    for (final mode in [null, ClassicMode(), RelaxMode(), ColorMode()]) {
      final game = await startGame(tester, mode: mode);
      final colored = mode is ColorMode;
      final [left, right] = [for (final peg in game.pegs) drawn(peg.render)];
      final [ringA, ringB] = [
        for (final ring in game.rings.take(2)) drawn(ring.front.render),
      ];

      expect(
        left.base,
        isSameColorAs(colored ? AppColors.ringA : AppColors.pegNeutral),
      );
      expect(
        right.base,
        isSameColorAs(colored ? AppColors.ringB : AppColors.pegNeutral),
      );
      final extra = colored ? 3 : 0;
      expect(right.lines - left.lines, extra, reason: '$mode');
      expect(ringB.lines - ringA.lines, extra, reason: '$mode');
      final [backA, backB] = [
        for (final ring in game.rings.take(2)) drawn(ring.render),
      ];
      expect(backB.lines, backA.lines);
    }
  });

  testWidgets('the groups have the same bodies in the colour mode', (
    tester,
  ) async {
    final game = await startGame(tester, mode: ColorMode());

    final [ringA, ringB, ...] = game.rings;
    expect(geometryOf(ringA.body), hasLength(2));
    expect(geometryOf(ringB.body), geometryOf(ringA.body));
    final [left, right] = game.pegs;
    expect(geometryOf(left.body), hasLength(1));
    expect(geometryOf(right.body), geometryOf(left.body));
  });

  group('a round', () {
    const g = 9.80665;
    // Upright, upside down, flat on its back and face, on either edge, and
    // the corners in between.
    final readings = [
      for (final x in [-g, -g / 2, 0.0, g / 2, g])
        for (final y in [-g, -g / 2, 0.0, g / 2, g]) (x: x, y: y),
    ];

    testWidgets('that is ready holds the gravity straight down to the tank '
        'floor, whatever the accelerometer reads', (tester) async {
      final game = await startGame(
        tester,
        rings: [atTheTop],
        mode: ClassicMode(),
      );

      for (final reading in readings) {
        game.setAccelerometer(reading);
        run(game, 0.5);
        expect(
          game.world.gravity,
          Vector2(0, game.params.gravity),
          reason: '$reading',
        );
      }
    });

    testWidgets('starts at the first pump, which is a pulse as well, and from '
        'then on the tilt sets the gravity at once', (tester) async {
      final audio = FakeAudio();
      final mode = ClassicMode();
      final game = await startGame(
        tester,
        audio: audio,
        rings: [onJet],
        mode: mode,
      );
      game.setAccelerometer((x: g, y: 0));
      run(game, 1);

      game
        ..pump(0)
        ..releasePump(0);
      expect(mode.state.value, RoundState.playing);
      expect(audio.played, contains('bup'));

      game.update(frame);
      expect(game.world.gravity.x, closeTo(-game.params.gravity, 1e-6));
      expect(game.world.gravity.y, closeTo(0, 1e-6));
      // Out of reach of the pulse, the ring would only drift to the left.
      expect(game.rings.single.body.linearVelocity.y, lessThan(0));
    });

    testWidgets('finishes in the frame in which the last ring is counted', (
      tester,
    ) async {
      final mode = ClassicMode();
      final aroundPeg = Vector2(defaults.pegXs[0], lyingY);
      final game = await startGame(tester, rings: [aroundPeg], mode: mode);
      // The right jet is out of reach of the ring.
      game
        ..pump(1)
        ..releasePump(1);

      var frames = 0;
      while (game.countedRings.value == 0 && frames < 60) {
        expect(mode.state.value, RoundState.playing);
        game.update(frame);
        frames++;
      }

      expect(game.countedRings.value, 1);
      expect(mode.state.value, RoundState.finished);
      expect(mode.clock.value.inMicroseconds, closeTo(frames * frame * 1e6, 1));
    });

    testWidgets('that is finished ignores the pump buttons and holds the '
        'gravity down', (tester) async {
      final audio = FakeAudio();
      final haptics = FakeHaptics();
      final mode = ClassicMode();
      final aroundPeg = Vector2(defaults.pegXs[0], lyingY);
      final game = await startGame(
        tester,
        audio: audio,
        haptics: haptics,
        rings: [aroundPeg],
        mode: mode,
      );
      game
        ..pump(1)
        ..releasePump(1);
      // Long enough for the bubbles of that pulse to be gone.
      run(game, 2);
      expect(mode.state.value, RoundState.finished);
      audio.played.clear();
      haptics.played.clear();

      game.setAccelerometer((x: 0, y: -g));
      for (final jet in [0, 1]) {
        game
          ..pump(jet)
          ..releasePump(jet);
      }
      run(game, 1);

      expect(audio.played, isNot(contains('bup')));
      expect(haptics.played, isEmpty);
      expect(game.bubbles.positions, isEmpty);
      expect(game.world.gravity, Vector2(0, game.params.gravity));
      expect(game.countedRings.value, 1);
    });

    testWidgets('that is finished stops a pulse that was still pushing', (
      tester,
    ) async {
      // A step that sums exactly, so the frame that counts the ring is known.
      const step = 1 / 64;
      final params = PhysicsParams()
        ..floorSlopeDegrees = 0
        ..floorFriction = 0.3;
      // A jet under the peg, so a pulse would lift the ring off it.
      params.jetXs[0] = params.pegXs[0];
      final mode = ClassicMode();
      final game = await startGame(
        tester,
        params: params,
        rings: [Vector2(params.pegXs[0], lyingY)],
        mode: mode,
      );
      final framesToCount = (params.pegConfirmTime / step).ceil();
      for (var i = 0; i < framesToCount - 1; i++) {
        game.update(step);
      }

      game
        ..pump(0)
        ..releasePump(0)
        ..update(step);
      expect(mode.state.value, RoundState.finished);
      for (var i = 0; i < 64; i++) {
        game.update(step);
      }

      expect(game.countedRings.value, 1);
    });

    testWidgets('starts again with restart: the rings are scattered and the '
        'round is ready', (tester) async {
      final mode = ClassicMode();
      final aroundPeg = Vector2(defaults.pegXs[0], lyingY);
      final game = await startGame(tester, rings: [aroundPeg], mode: mode);
      game
        ..pump(1)
        ..releasePump(1);
      run(game, 1);
      expect(mode.state.value, RoundState.finished);

      game.restart();

      expect(mode.state.value, RoundState.ready);
      expect(mode.clock.value, Duration.zero);
      expect(game.countedRings.value, 0);
      expect(pegsThrough(game.rings.single), isEmpty);
    });

    testWidgets('of Relax fades the counted ring away and scatters it near '
        'the floor, off the peg', (tester) async {
      final mode = RelaxMode();
      final aroundPeg = Vector2(defaults.pegXs[0], lyingY);
      final game = await startGame(tester, rings: [aroundPeg], mode: mode);
      final ring = game.rings.single;
      game
        ..pump(1)
        ..releasePump(1);
      run(game, 1);
      expect(mode.celebrating.value, isTrue);
      expect(ring.opacity, 1);

      var faintest = 1.0;
      var frames = 0;
      while (mode.celebrating.value && frames++ < 180) {
        game.update(frame);
        faintest = min(faintest, ring.opacity);
      }

      expect(faintest, lessThan(0.05));
      expect(game.countedRings.value, 0);
      expect(pegsThrough(ring), isEmpty);
      run(game, 1);
      expect(ring.opacity, 1);
      expect(mode.state.value, RoundState.playing);
    });

    testWidgets('that is paused stands still and ignores the pump buttons, '
        'and once resumed the pulse pushes on', (tester) async {
      final audio = FakeAudio();
      final mode = ClassicMode();
      final game = await startGame(
        tester,
        audio: audio,
        rings: [onJet],
        mode: mode,
      );
      game
        ..pump(0)
        ..releasePump(0);
      run(game, 0.1);
      final ring = game.rings.single;
      final position = ring.body.position.clone();
      final bubbles = [...game.bubbles.positions];
      final clock = mode.clock.value;
      audio.played.clear();

      mode.pause();
      game.setAccelerometer((x: g, y: 0));
      game
        ..pump(1)
        ..releasePump(1);
      run(game, 2);

      expect(ring.body.position, position);
      expect(game.bubbles.positions, bubbles);
      expect(mode.clock.value, clock);
      expect(audio.played, isEmpty);

      mode.resume();
      run(game, 0.1);
      expect(ring.body.position.y, lessThan(position.y));
    });
  });
}
