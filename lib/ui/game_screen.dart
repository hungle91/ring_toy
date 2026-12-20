import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game/physics_params.dart';
import '../game/ring_toy_game.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.params, this.tankOverlayBuilder});

  final PhysicsParams params;

  final Widget Function(RingToyGame game)? tankOverlayBuilder;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final _game = RingToyGame(widget.params);

  @override
  Widget build(BuildContext context) {
    final params = widget.params;
    final tankOverlayBuilder = widget.tankOverlayBuilder;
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
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      GameWidget(game: _game),
                      if (tankOverlayBuilder != null) tankOverlayBuilder(_game),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _PumpButton(game: _game, jetIndex: 0, label: 'Bơm trái'),
                  _PumpButton(game: _game, jetIndex: 1, label: 'Bơm phải'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Temporary look, until the pump buttons are drawn properly.
class _PumpButton extends StatelessWidget {
  const _PumpButton({
    required this.game,
    required this.jetIndex,
    required this.label,
  });

  final RingToyGame game;
  final int jetIndex;
  final String label;

  // A pulse starts when the finger lands, not when it lifts. The game decides
  // what holding the button does.
  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => game.pump(jetIndex),
    onPointerUp: (_) => game.releasePump(jetIndex),
    onPointerCancel: (_) => game.releasePump(jetIndex),
    child: FilledButton(onPressed: () {}, child: Text(label)),
  );
}
