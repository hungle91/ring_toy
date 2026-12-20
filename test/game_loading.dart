import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/ring_toy_game.dart';

/// Pumps frames until the rings of [game] are in the physics world.
Future<void> pumpUntilLoaded(WidgetTester tester, RingToyGame game) async {
  bool loaded() =>
      game.rings.isNotEmpty && game.rings.every((ring) => ring.isMounted);
  for (var i = 0; i < 10 && !loaded(); i++) {
    await tester.pump();
  }
  expect(loaded(), isTrue);
}
