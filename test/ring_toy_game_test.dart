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

Future<RingToyGame> startGame(
  WidgetTester tester, {
  PhysicsParams? params,
  int seed = 1,
}) async {
  final game = RingToyGame(params ?? PhysicsParams(), random: Random(seed));
  await tester.pumpWidget(GameWidget(key: ObjectKey(game), game: game));
  for (var i = 0; i < 10 && game.rings.any((ring) => !ring.isMounted); i++) {
    await tester.pump();
  }
  expect(game.rings, hasLength(3));
  expect(game.rings.every((ring) => ring.isMounted), isTrue);
  return game;
}

void run(RingToyGame game, double seconds, {void Function()? eachFrame}) {
  for (var i = 0; i < (seconds / frame).round(); i++) {
    game.update(frame);
    eachFrame?.call();
  }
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
    final ring = game.rings[onJet];
    run(game, 5);
    final restingY = ring.body.position.y;

    game.pump(0);
    var highestY = restingY;
    run(game, 2, eachFrame: () => highestY = min(highestY, ring.body.position.y));

    // Pegs are 3 units tall.
    expect(restingY - highestY, greaterThan(3));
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

  testWidgets('a pulse leaves a ring outside the force zone alone', (
    tester,
  ) async {
    final game = await startGame(tester);
    final ring = game.rings[dropped];
    run(game, 5);
    final resting = ring.body.position.clone();

    game.pump(0);
    run(game, 0.35);

    expect(ring.body.position.distanceTo(resting), lessThan(0.01));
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
    final game = await startGame(tester);
    final params = game.params;
    final random = Random(7);

    for (var i = 0; i < 30 * 60; i++) {
      if (random.nextDouble() < 0.05) game.pump(random.nextInt(2));
      game.update(random.nextDouble() < 0.02 ? 0.1 : frame);
      for (final rim in game.rings.expand((ring) => ring.rims)) {
        expect(rim.x, inInclusiveRange(0, params.tankWidth));
        expect(rim.y, inInclusiveRange(0, params.tankHeight));
      }
    }
  });

  testWidgets('pulses differ in strength only when the spread allows it', (
    tester,
  ) async {
    Future<double> lift({required int seed, required double spread}) async {
      final game = await startGame(
        tester,
        params: PhysicsParams()..pulseStrengthSpread = spread,
        seed: seed,
      );
      final ring = game.rings[onJet];
      run(game, 5);
      final restingY = ring.body.position.y;
      game.pump(0);
      var highestY = restingY;
      run(
        game,
        2,
        eachFrame: () => highestY = min(highestY, ring.body.position.y),
      );
      return restingY - highestY;
    }

    expect(
      await lift(seed: 1, spread: 0.1),
      isNot(closeTo(await lift(seed: 2, spread: 0.1), 0.1)),
    );
    expect(
      await lift(seed: 1, spread: 0),
      closeTo(await lift(seed: 2, spread: 0), 1e-6),
    );
  });
}
