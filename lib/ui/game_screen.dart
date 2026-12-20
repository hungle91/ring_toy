import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../game/physics_params.dart';
import '../game/ring_toy_game.dart';
import 'plastic.dart';
import 'tokens.dart';

// Dark icons: white ones do not stand out on the shell.
const _systemBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarIconBrightness: Brightness.dark,
);

/// The play screen: the shell, with the HUD bar, the tank window and the two
/// pump buttons from top to bottom.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.params,
    this.tankOverlayBuilder,
    this.showForceZones = false,
  });

  final PhysicsParams params;

  final Widget Function(RingToyGame game)? tankOverlayBuilder;

  /// See [RingToyGame.showForceZones].
  final bool showForceZones;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final _game = RingToyGame(
    widget.params,
    showForceZones: widget.showForceZones,
  );

  @override
  Widget build(BuildContext context) {
    final params = widget.params;
    final tankOverlayBuilder = widget.tankOverlayBuilder;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _systemBars,
      child: Scaffold(
        backgroundColor: AppColors.shellEdge,
        body: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.shellBase,
            borderRadius: BorderRadius.circular(AppRadius.shell),
            border: Border.all(
              color: AppColors.shellEdge,
              width: AppStroke.edge,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                SizedBox(
                  height: AppLayout.hudHeight,
                  // Temporary, for checking the slices on a device.
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _game.resetRings,
                      child: const Text('Thả lại'),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.s4,
                    ),
                    child: Center(
                      child: _TankWindow(
                        aspectRatio: params.tankWidth / params.tankHeight,
                        game: GameWidget(game: _game),
                        overlay: tankOverlayBuilder?.call(_game),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: AppLayout.pumpZoneHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.s6,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _PumpButton(
                          game: _game,
                          jetIndex: 0,
                          label: 'Bơm trái',
                        ),
                        _PumpButton(
                          game: _game,
                          jetIndex: 1,
                          label: 'Bơm phải',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The tank seen through a rounded window, sunk into the shell. The frame is
/// outside the tank, so it hides no ring lying against a wall.
class _TankWindow extends StatelessWidget {
  const _TankWindow({
    required this.aspectRatio,
    required this.game,
    this.overlay,
  });

  final double aspectRatio;
  final Widget game;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.shellEdge, width: AppStroke.edge),
      borderRadius: BorderRadius.circular(AppRadius.lg + AppStroke.edge),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppStroke.edge),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.tankMaxWidth),
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Stack(
              fit: StackFit.expand,
              children: [
                game,
                // The game repaints every frame; this keeps the blur from
                // being drawn again with it.
                const IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: _InnerShadow()),
                  ),
                ),
                ?overlay,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A shadow cast inwards from the edges of the window, deepest at the top.
class _InnerShadow extends CustomPainter {
  const _InnerShadow();

  @override
  void paint(Canvas canvas, Size size) {
    final shadow = AppShadow.sm;
    final window = Offset.zero & size;
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(window.inflate(shadow.blurRadius + shadow.offset.distance))
        ..addRRect(
          RRect.fromRectAndRadius(
            window.shift(shadow.offset),
            const Radius.circular(AppRadius.lg),
          ),
        ),
      shadow.toPaint(),
    );
  }

  @override
  bool shouldRepaint(_InnerShadow oldDelegate) => false;
}

class _PumpButton extends StatefulWidget {
  const _PumpButton({
    required this.game,
    required this.jetIndex,
    required this.label,
  });

  final RingToyGame game;
  final int jetIndex;
  final String label;

  @override
  State<_PumpButton> createState() => _PumpButtonState();
}

class _PumpButtonState extends State<_PumpButton> {
  // The button stays down until the last finger on it lifts.
  var _fingers = 0;

  // A pulse starts when a finger lands, not when it lifts. The game decides
  // what holding the button does.
  void _press() {
    widget.game.pump(widget.jetIndex);
    setState(() => _fingers++);
  }

  void _lift() {
    setState(() => _fingers--);
    if (_fingers == 0) widget.game.releasePump(widget.jetIndex);
  }

  // A screen reader taps without holding: one pulse.
  void _tap() => widget.game
    ..pump(widget.jetIndex)
    ..releasePump(widget.jetIndex);

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: widget.label,
    onTap: _tap,
    child: Listener(
      onPointerDown: (_) => _press(),
      onPointerUp: (_) => _lift(),
      onPointerCancel: (_) => _lift(),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _fingers > 0 ? 1 : 0),
        duration: AppMotion.press,
        curve: AppMotion.pressCurve,
        builder: (context, pressed, _) => CustomPaint(
          size: const Size(AppTouch.pump, AppTouch.pump + AppDepth.pump),
          painter: _PumpPainter(pressed),
        ),
      ),
    ),
  );
}

// Logical pixels.
const _pumpLightWidth = 4.0;

final _pumpWallFill = Paint()..color = AppColors.pumpShade;
final _pumpWallOutline = Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = AppStroke.outline
  ..color = AppColors.outline;

// Every pump button has the same size, so the face is worked out once.
final _pumpFace = Plastic(
  Path()..addOval(Offset.zero & const Size.square(AppTouch.pump)),
  base: AppColors.pumpBase,
  shade: AppColors.pumpShade,
  light: _pumpLightWidth,
);

/// The face of a pump button on its wall, [pressed] from 0 when up to 1 when
/// all the way down.
class _PumpPainter extends CustomPainter {
  const _PumpPainter(this.pressed);

  final double pressed;

  @override
  void paint(Canvas canvas, Size size) {
    final top = (AppDepth.pump - AppDepth.pumpPressed) * pressed;
    final wall = RRect.fromLTRBR(
      0,
      top,
      AppTouch.pump,
      AppTouch.pump + AppDepth.pump,
      const Radius.circular(AppTouch.pump / 2),
    );
    canvas
      ..drawRRect(wall, _pumpWallFill)
      ..drawRRect(wall, _pumpWallOutline)
      ..translate(0, top);
    _pumpFace.paint(
      canvas,
      fill: Color.lerp(AppColors.pumpBase, AppColors.pumpShade, pressed),
    );
  }

  @override
  bool shouldRepaint(_PumpPainter oldDelegate) =>
      oldDelegate.pressed != pressed;
}
