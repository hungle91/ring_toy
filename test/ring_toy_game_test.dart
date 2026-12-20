import 'dart:math';

import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/game/ring_toy_game.dart';

import 'game_loading.dart';

const frame = 1 / 60;

// Rings by their place in PhysicsParams.ringSpawns.
const onJet = 0;
const halfInZone = 1;
const dropped = 2;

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

Future<RingToyGame> startGame(
  WidgetTester tester, {
  PhysicsParams? params,
  Random? random,
}) async {
  final game = RingToyGame(params ?? PhysicsParams(), random: random);
  await tester.pumpWidget(GameWidget(key: ObjectKey(game), game: game));
  await pumpUntilLoaded(tester, game);
  return game;
}

void run(RingToyGame game, double seconds, {void Function()? eachFrame}) {
  for (var i = 0; i < (seconds / frame).round(); i++) {
    game.update(frame);
    eachFrame?.call();
  }
}

/// How far the ring resting on the left jet rises in the next two seconds.
double riseOfRingOnJet(RingToyGame game) {
  final ring = game.rings[onJet];
  final restingY = ring.body.position.y;
  var highestY = restingY;
  run(game, 2, eachFrame: () => highestY = min(highestY, ring.body.position.y));
  return restingY - highestY;
}

/// How far pumping the left jet lifts the ring resting on it.
double liftOfRingOnJet(RingToyGame game) {
  game.pump(0);
  return riseOfRingOnJet(game);
}

/// How long the ring dropped from the top takes to reach the floor.
double secondsToSink(RingToyGame game) {
  final ring = game.rings[dropped];
  final restingY = game.params.tankHeight - game.params.rimRadius;
  var seconds = 0.0;
  while (ring.body.position.y < restingY - 0.05 && seconds < 20) {
    game.update(frame);
    seconds += frame;
  }
  return seconds;
}

void main() {
  testWidgets(
    'a ring dropped from the top reaches the floor in 2 to 4 seconds '
    '(spec criterion 7)',
    (tester) async {
      final game = await startGame(tester);

      expect(secondsToSink(game), inInclusiveRange(2, 4));
    },
  );

  testWidgets('applyParams makes a new gravity and damping take effect on the '
      'rings already in the tank', (tester) async {
    final heavier = await startGame(tester);
    heavier.params.gravity = 16;
    heavier.applyParams();
    // Twice the gravity sinks a ring twice as fast as the usual 3.4 seconds.
    expect(secondsToSink(heavier), inInclusiveRange(1.2, 2.2));

    final thicker = await startGame(tester);
    thicker.params.linearDamping = 3;
    thicker.applyParams();
    // Twice the drag halves the sinking speed.
    expect(secondsToSink(thicker), inInclusiveRange(5, 8));
  });

  testWidgets('applyParams makes a new restitution take effect', (
    tester,
  ) async {
    final game = await startGame(tester);
    final ring = game.rings[dropped];
    game.params.restitution = 0.9;
    game.applyParams();
    secondsToSink(game);
    final floorY = ring.body.position.y;

    var highestY = floorY;
    run(game, 2, eachFrame: () => highestY = min(highestY, ring.body.position.y));

    // At the starting restitution of 0.2 the ring hops less than 0.1 units.
    expect(floorY - highestY, greaterThan(0.4));
  });

  testWidgets('applyParams makes a new angular damping take effect', (
    tester,
  ) async {
    Future<double> largestTurn(double angularDamping) async {
      final game = await startGame(tester, random: FixedRandom(0.5));
      final ring = game.rings[halfInZone];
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
      final params = PhysicsParams();
      params.ringSpawns = [(x: 5, y: params.tankHeight - params.rimRadius)];
      final game = await startGame(tester, params: params);
      final ring = game.rings.single;
      params.friction = friction;
      game.applyParams();
      run(game, 1);
      final startX = ring.body.position.x;

      ring.body.linearVelocity = Vector2(3, 0);
      run(game, 3);
      return ring.body.position.x - startX;
    }

    expect(await slide(1), lessThan(await slide(0) / 2));
  });

  testWidgets('holding the pump button sprays on only in hold-to-spray mode', (
    tester,
  ) async {
    Future<double> lift({required bool holdToSpray, required bool held}) async {
      final game = await startGame(
        tester,
        params: PhysicsParams()..holdToSpray = holdToSpray,
        random: FixedRandom(0.5),
      );
      run(game, 5);
      game.pump(0);
      if (!held) game.releasePump(0);
      return riseOfRingOnJet(game);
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
    );
    final ring = game.rings[onJet];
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
    final game = await startGame(tester);
    run(game, 5);

    // Pegs are 3 units tall.
    expect(liftOfRingOnJet(game), greaterThan(3));
  });

  testWidgets('a pulse flips the ring that has one rim in the force zone', (
    tester,
  ) async {
    final game = await startGame(tester);
    final ring = game.rings[halfInZone];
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
    params.ringSpawns = [
      (x: params.jetXs[1], y: params.tankHeight - params.rimRadius),
    ];
    final game = await startGame(tester, params: params);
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
      final game = await startGame(tester, random: FixedRandom(0.5));
      run(game, 5);
      game.pump(0);
      if (emptyFrameFirst) game.update(0);
      game.update(frame);
      return game.rings[onJet].body.linearVelocity.length;
    }

    expect(
      await speedAfterOneFrame(emptyFrameFirst: true),
      closeTo(await speedAfterOneFrame(emptyFrameFirst: false), 1e-6),
    );
  });

  testWidgets('a frozen frame advances the physics by at most 1/30 second', (
    tester,
  ) async {
    final game = await startGame(tester);
    final ring = game.rings[dropped];
    run(game, 1);
    final before = ring.body.position.y;

    game.update(1);

    // A ring sinks at 5.3 units/s at most.
    expect(ring.body.position.y - before, inExclusiveRange(0, 5.4 / 30));
  });

  testWidgets('resetRings puts every ring back on its spawn, at rest', (
    tester,
  ) async {
    final game = await startGame(tester);
    run(game, 5);
    game.pump(0);
    run(game, 0.1);

    game.resetRings();

    for (final (index, ring) in game.rings.indexed) {
      final spawn = game.params.ringSpawns[index];
      expect(ring.body.position.x, closeTo(spawn.x, 1e-4));
      expect(ring.body.position.y, closeTo(spawn.y, 1e-4));
      expect(ring.body.angle, closeTo(0, 1e-4));
      expect(ring.body.linearVelocity.length, 0);
      expect(ring.body.angularVelocity, 0);
    }

    // The pulse that was in flight is gone too.
    final ring = game.rings[onJet];
    run(game, 0.2);
    expect(ring.body.position.y, closeTo(game.params.ringSpawns[onJet].y, 0.01));
  });

  testWidgets('no rim leaves the tank in 30 seconds of random pumping', (
    tester,
  ) async {
    final game = await startGame(tester, random: Random(1));
    final params = game.params;
    final random = Random(7);
    // A rim may sink this far into a wall before the contact pushes it back.
    const give = 0.05;
    final nearest = params.rimRadius - give;

    for (var i = 0; i < 30 * 60; i++) {
      if (random.nextDouble() < 0.05) {
        game.pump(random.nextInt(params.jetXs.length));
      }
      game.update(random.nextDouble() < 0.02 ? 0.1 : frame);
      for (final rim in game.rings.expand((ring) => ring.rims)) {
        expect(rim.x, inInclusiveRange(nearest, params.tankWidth - nearest));
        expect(rim.y, inInclusiveRange(nearest, params.tankHeight - nearest));
      }
    }
  });

  testWidgets('the strength of a pulse follows the random draw, within the '
      'spread', (tester) async {
    Future<double> lift({required double draw, required double spread}) async {
      final game = await startGame(
        tester,
        params: PhysicsParams()..pulseStrengthSpread = spread,
        random: FixedRandom(draw),
      );
      run(game, 5);
      return liftOfRingOnJet(game);
    }

    final weakest = await lift(draw: 0, spread: 0.1);
    final strongest = await lift(draw: 1, spread: 0.1);
    final unspread = await lift(draw: 0, spread: 0);

    expect(unspread, inExclusiveRange(weakest, strongest));
    expect(await lift(draw: 1, spread: 0), closeTo(unspread, 1e-6));
  });
}
