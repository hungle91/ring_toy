import 'dart:math';

import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/game/ring_toy_game.dart';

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
  bool loaded() =>
      game.rings.isNotEmpty && game.rings.every((ring) => ring.isMounted);
  for (var i = 0; i < 10 && !loaded(); i++) {
    await tester.pump();
  }
  expect(loaded(), isTrue);
  return game;
}

void run(RingToyGame game, double seconds, {void Function()? eachFrame}) {
  for (var i = 0; i < (seconds / frame).round(); i++) {
    game.update(frame);
    eachFrame?.call();
  }
}

/// How far one pulse of the left jet lifts the ring resting on it.
double liftOfRingOnJet(RingToyGame game) {
  final ring = game.rings[onJet];
  final restingY = ring.body.position.y;
  game.pump(0);
  var highestY = restingY;
  run(game, 2, eachFrame: () => highestY = min(highestY, ring.body.position.y));
  return restingY - highestY;
}

void main() {
  testWidgets(
    'a ring dropped from the top reaches the floor in 2 to 4 seconds '
    '(spec criterion 7)',
    (tester) async {
      final game = await startGame(tester);
      final ring = game.rings[dropped];
      final restingY = game.params.tankHeight - game.params.rimRadius;

      var seconds = 0.0;
      while (ring.body.position.y < restingY - 0.05 && seconds < 10) {
        game.update(frame);
        seconds += frame;
      }

      expect(seconds, inInclusiveRange(2, 4));
    },
  );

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
