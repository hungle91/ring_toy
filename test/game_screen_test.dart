import 'dart:math';

import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/game/ring_toy_game.dart';
import 'package:ring_toy/ui/game_screen.dart';
import 'package:ring_toy/ui/tokens.dart';
import 'package:ring_toy/ui/tuning_panel.dart';

import 'game_loading.dart';

const frame = Duration(milliseconds: 16);

Future<RingToyGame> pumpScreen(WidgetTester tester, GameScreen screen) async {
  await tester.pumpWidget(MaterialApp(home: screen));
  final game = tester
      .widget<GameWidget<RingToyGame>>(find.byType(GameWidget<RingToyGame>))
      .game!;
  await pumpUntilLoaded(tester, game);
  return game;
}

void main() {
  testWidgets('without a tank overlay there is no tuning button', (
    tester,
  ) async {
    await pumpScreen(tester, GameScreen(params: PhysicsParams()));

    expect(find.text('Chỉnh'), findsNothing);
    expect(find.bySemanticsLabel('Bơm trái'), findsOneWidget);
    expect(find.bySemanticsLabel('Bơm phải'), findsOneWidget);
  });

  testWidgets('the open tuning panel leaves the pump and reset buttons in '
      'reach', (tester) async {
    final params = PhysicsParams();
    await pumpScreen(
      tester,
      GameScreen(
        params: params,
        tankOverlayBuilder: (game) =>
            TuningPanel(params: params, onChanged: game.applyParams),
      ),
    );

    await tester.tap(find.text('Chỉnh'));
    await tester.pump();

    expect(find.byType(Slider), findsWidgets);
    expect(find.bySemanticsLabel('Bơm trái').hitTestable(), findsOneWidget);
    expect(find.bySemanticsLabel('Bơm phải').hitTestable(), findsOneWidget);
    expect(find.text('Thả lại').hitTestable(), findsOneWidget);
  });

  testWidgets('the position sliders of the tuning panel move a jet and a peg '
      'in the tank', (tester) async {
    final params = PhysicsParams()..ringCount = 1;
    final game = await pumpScreen(
      tester,
      GameScreen(
        params: params,
        tankOverlayBuilder: (game) =>
            TuningPanel(params: params, onChanged: game.applyParams),
      ),
    );
    final ring = game.rings.single;
    final middle = params.tankWidth / 2;
    // Between the pegs, out of reach of both jets.
    ring.moveTo(Vector2(middle, params.lyingRingY));
    await tester.tap(find.text('Chỉnh'));
    await tester.pump();

    Future<void> slideToTheMiddle(String name) async {
      final slider = find.descendant(
        of: find.byKey(ValueKey(name)),
        matching: find.byType(Slider),
      );
      await tester.ensureVisible(slider);
      await tester.pump();
      await tester.tap(slider);
      await tester.pump();
    }

    await slideToTheMiddle('jetXs[0]');
    final gesture = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel('Bơm trái')),
    );
    for (var i = 0; i < 30; i++) {
      await tester.pump(frame);
    }
    await gesture.up();
    expect(params.lyingRingY - ring.body.position.y, greaterThan(1));

    await slideToTheMiddle('pegXs[0]');
    expect(game.pegs[0].body.position.x, closeTo(middle, 0.1));
  });

  testWidgets('holding Bơm trái in hold-to-spray mode lifts the ring until '
      'the button is let go', (tester) async {
    final params = PhysicsParams()
      ..holdToSpray = true
      ..ringCount = 1;
    final game = await pumpScreen(tester, GameScreen(params: params));
    final ring = game.rings.single;
    ring.moveTo(Vector2(params.jetXs[0], params.lyingRingY));
    final restingY = ring.body.position.y;

    final gesture = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel('Bơm trái')),
    );
    for (var i = 0; i < 60; i++) {
      await tester.pump(frame);
    }
    // One pulse lifts the ring 5 to 6 units.
    expect(restingY - ring.body.position.y, greaterThan(10));

    await gesture.up();
    for (var i = 0; i < 600; i++) {
      await tester.pump(frame);
    }
    expect(ring.body.position.y, closeTo(restingY, 0.05));
  });

  testWidgets('Thả lại scatters the rings again', (tester) async {
    final game = await pumpScreen(tester, GameScreen(params: PhysicsParams()));
    List<double> xs() => [for (final ring in game.rings) ring.body.position.x];
    final before = xs();

    await tester.tap(find.text('Thả lại'));

    expect(xs(), isNot(before));
  });

  testWidgets('both pump buttons can be pressed at the same time', (
    tester,
  ) async {
    final params = PhysicsParams()..ringCount = 2;
    final game = await pumpScreen(tester, GameScreen(params: params));
    for (final (index, ring) in game.rings.indexed) {
      ring.moveTo(Vector2(params.jetXs[index], params.lyingRingY));
    }

    final left = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel('Bơm trái')),
      pointer: 1,
    );
    final right = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel('Bơm phải')),
      pointer: 2,
    );
    for (var i = 0; i < 30; i++) {
      await tester.pump(frame);
    }
    await left.up();
    await right.up();

    for (final ring in game.rings) {
      expect(params.lyingRingY - ring.body.position.y, greaterThan(1));
    }
  });

  testWidgets('each pump button is a button at least as big as the pump '
      'touch target, named for the screen reader', (tester) async {
    await pumpScreen(tester, GameScreen(params: PhysicsParams()));

    for (final label in ['Bơm trái', 'Bơm phải']) {
      final button = find.bySemanticsLabel(label);
      final size = tester.getSize(button);
      expect(size.width, greaterThanOrEqualTo(AppTouch.pump));
      expect(size.height, greaterThanOrEqualTo(AppTouch.pump));
      expect(
        tester.getSemantics(button),
        isSemantics(label: label, isButton: true, hasTapAction: true),
      );
      expect(find.text(label), findsNothing);
    }
  });

  testWidgets('a tap from the screen reader on Bơm trái gives one pulse, even '
      'in hold-to-spray mode', (tester) async {
    final params = PhysicsParams()
      ..holdToSpray = true
      ..ringCount = 1;
    final game = await pumpScreen(tester, GameScreen(params: params));
    final ring = game.rings.single;
    ring.moveTo(Vector2(params.jetXs[0], params.lyingRingY));
    final restingY = ring.body.position.y;

    tester.semantics.tap(find.semantics.byLabel('Bơm trái'));
    var highestY = restingY;
    for (var i = 0; i < 60; i++) {
      await tester.pump(frame);
      highestY = min(highestY, ring.body.position.y);
    }

    // One pulse lifts the ring 5 to 6 units; spraying on lifts it further.
    expect(restingY - highestY, inInclusiveRange(1, 8));
  });

  testWidgets('Bơm trái stays down in hold-to-spray mode until the last of '
      'two fingers on it lifts', (tester) async {
    final params = PhysicsParams()
      ..holdToSpray = true
      ..ringCount = 1;
    final game = await pumpScreen(tester, GameScreen(params: params));
    final ring = game.rings.single;
    ring.moveTo(Vector2(params.jetXs[0], params.lyingRingY));
    final restingY = ring.body.position.y;
    final button = tester.getCenter(find.bySemanticsLabel('Bơm trái'));

    final first = await tester.startGesture(button, pointer: 1);
    final second = await tester.startGesture(button, pointer: 2);
    await first.up();
    for (var i = 0; i < 60; i++) {
      await tester.pump(frame);
    }
    expect(restingY - ring.body.position.y, greaterThan(10));

    await second.up();
    for (var i = 0; i < 600; i++) {
      await tester.pump(frame);
    }
    expect(ring.body.position.y, closeTo(restingY, 0.05));
  });
}
