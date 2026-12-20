import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game/physics_params.dart';
import '../game/ring_toy_game.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.params});

  final PhysicsParams params;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final _game = RingToyGame(widget.params);

  @override
  Widget build(BuildContext context) {
    final params = widget.params;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Temporary, for checking the first slice on a device.
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _game.resetRings,
                child: const Text('Thả lại'),
              ),
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: params.tankWidth / params.tankHeight,
                  child: GameWidget(game: _game),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.all(24),
                // A pulse starts when the finger lands, not when it lifts, and
                // holding the button does nothing more.
                child: Listener(
                  onPointerDown: (_) => _game.pump(0),
                  child: FilledButton(
                    onPressed: () {},
                    child: const Text('Bơm trái'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
