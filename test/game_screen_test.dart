import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/game/ring_toy_game.dart';
import 'package:ring_toy/ui/game_screen.dart';
import 'package:ring_toy/ui/tuning_panel.dart';

import 'game_loading.dart';

const frame = Duration(milliseconds: 16);

double floorY(PhysicsParams params) => params.tankHeight - params.rimRadius;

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
    expect(find.text('Bơm trái'), findsOneWidget);
    expect(find.text('Bơm phải'), findsOneWidget);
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
    expect(find.text('Bơm trái').hitTestable(), findsOneWidget);
    expect(find.text('Bơm phải').hitTestable(), findsOneWidget);
    expect(find.text('Thả lại').hitTestable(), findsOneWidget);
  });

  testWidgets('holding Bơm trái in hold-to-spray mode lifts the ring until '
      'the button is let go', (tester) async {
    final params = PhysicsParams()
      ..holdToSpray = true
      ..ringCount = 1;
    final game = await pumpScreen(tester, GameScreen(params: params));
    final ring = game.rings.single;
    ring.moveTo(Vector2(params.jetXs[0], floorY(params)));
    final restingY = ring.body.position.y;

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Bơm trái')),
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

  testWidgets('both pump buttons can be pressed at the same time', (
    tester,
  ) async {
    final params = PhysicsParams()..ringCount = 2;
    final game = await pumpScreen(tester, GameScreen(params: params));
    for (final (index, ring) in game.rings.indexed) {
      ring.moveTo(Vector2(params.jetXs[index], floorY(params)));
    }

    final left = await tester.startGesture(
      tester.getCenter(find.text('Bơm trái')),
      pointer: 1,
    );
    final right = await tester.startGesture(
      tester.getCenter(find.text('Bơm phải')),
      pointer: 2,
    );
    for (var i = 0; i < 30; i++) {
      await tester.pump(frame);
    }
    await left.up();
    await right.up();

    for (final ring in game.rings) {
      expect(floorY(params) - ring.body.position.y, greaterThan(1));
    }
  });
}
