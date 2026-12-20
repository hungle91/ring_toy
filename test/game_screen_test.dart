import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/game/ring_toy_game.dart';
import 'package:ring_toy/ui/game_screen.dart';
import 'package:ring_toy/ui/tuning_panel.dart';

const frame = Duration(milliseconds: 16);

Future<RingToyGame> pumpScreen(WidgetTester tester, GameScreen screen) async {
  await tester.pumpWidget(MaterialApp(home: screen));
  final game = tester
      .widget<GameWidget<RingToyGame>>(find.byType(GameWidget<RingToyGame>))
      .game!;
  bool loaded() =>
      game.rings.isNotEmpty && game.rings.every((ring) => ring.isMounted);
  for (var i = 0; i < 10 && !loaded(); i++) {
    await tester.pump();
  }
  expect(loaded(), isTrue);
  return game;
}

void main() {
  testWidgets('without a tank overlay there is no tuning button', (
    tester,
  ) async {
    await pumpScreen(tester, GameScreen(params: PhysicsParams()));

    expect(find.text('Chỉnh'), findsNothing);
    expect(find.text('Bơm trái'), findsOneWidget);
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
    expect(find.text('Thả lại').hitTestable(), findsOneWidget);
  });

  testWidgets('holding Bơm trái in hold-to-spray mode lifts the ring until '
      'the button is let go', (tester) async {
    final game = await pumpScreen(
      tester,
      GameScreen(params: PhysicsParams()..holdToSpray = true),
    );
    final ring = game.rings.first;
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
}
