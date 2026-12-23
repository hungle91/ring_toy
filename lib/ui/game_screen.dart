import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../game/modes/classic_mode.dart';
import '../game/modes/color_mode.dart';
import '../game/modes/game_mode.dart';
import '../game/modes/relax_mode.dart';
import '../game/physics_params.dart';
import '../game/ring_toy_game.dart';
import '../game/tilt.dart';
import '../l10n/app_localizations.dart';
import '../services/ads.dart';
import '../services/audio.dart';
import '../services/haptics.dart';
import '../services/purchases.dart';
import '../services/screen_awake.dart';
import '../services/storage.dart';
import 'clock_text.dart';
import 'components/ad_slot.dart';
import 'components/app_dialog.dart';
import 'components/app_icon_button.dart';
import 'components/pressable.dart';
import 'components/shell.dart';
import 'pause_dialog.dart';
import 'plastic.dart';
import 'result_dialog.dart';
import 'tokens.dart';

/// The play screen: the shell, with the HUD bar, the tank window and the two
/// pump buttons from top to bottom.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.params,
    this.mode,
    this.accelerometer,
    this.tankOverlayBuilder,
    this.showForceZones = false,
    this.audio,
    this.haptics,
    this.screenAwake,
    this.storage,
    this.purchases,
    this.ads,
  });

  final PhysicsParams params;

  /// The rules to play by; Classic without it. Read only when the screen
  /// opens.
  final GameMode? mode;

  /// See [RingToyGame.audio].
  final Audio? audio;
  final Haptics? haptics;

  /// Kept on while this screen is open and the round is neither paused nor
  /// won, so that the screen stays lit however long the player only tilts the
  /// phone.
  final ScreenAwake? screenAwake;

  /// Keeps the best time. Without it Kết quả shows only the time.
  final Storage? storage;

  /// Tells whether the player owns the full version, which has no ads.
  final Purchases? purchases;

  /// Gives the banner of Kết quả, is told of each round won, and may show a
  /// full-screen ad once the player leaves Kết quả. To be given only where
  /// such ads are allowed.
  final Ads? ads;

  /// The readings that tilt the gravity in the tank; see
  /// [RingToyGame.setAccelerometer]. Listened to only while the app is in the
  /// foreground, [PhysicsParams.tiltEnabled] is on and the round is not
  /// paused. Without it, or once it gives an error, the gravity points to the
  /// tank floor.
  final Stream<Xy>? accelerometer;

  /// Builds what lies over the tank. To be given [params] and to call
  /// `onParamsChanged` after changing them.
  final Widget Function(VoidCallback onParamsChanged)? tankOverlayBuilder;

  /// See [RingToyGame.showForceZones].
  final bool showForceZones;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final _mode = widget.mode ?? ClassicMode();
  late final _game = RingToyGame(
    widget.params,
    showForceZones: widget.showForceZones,
    audio: widget.audio,
    haptics: widget.haptics,
    mode: _mode,
  );
  late final AppLifecycleListener _lifecycle;
  late bool _foreground;
  // The stream gave an error, as it does on a phone without the sensor.
  var _noAccelerometer = false;
  StreamSubscription<Xy>? _accelerometer;
  // The banner of the next Kết quả.
  AdBanner? _banner;

  @override
  void initState() {
    super.initState();
    _loadBanner();
    widget.screenAwake?.keep(true);
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _foreground = _onScreen(state);
        _listenToAccelerometer();
        // The player cannot touch the round under the notification shade
        // either, so losing the focus pauses it, not only the background.
        if (state != AppLifecycleState.resumed &&
            _mode.state.value == RoundState.playing) {
          _pause();
        }
      },
    );
    _foreground = _onScreen(WidgetsBinding.instance.lifecycleState);
    _listenToAccelerometer();
    _mode.state.addListener(_followRound);
    if (_mode case RelaxMode(:final celebrating)) {
      celebrating.addListener(_celebrate);
    }
  }

  // An inactive app, under a system dialog for one, is still on screen. The
  // state is not known before the platform first reports it.
  static bool _onScreen(AppLifecycleState? state) =>
      state == null ||
      state == AppLifecycleState.resumed ||
      state == AppLifecycleState.inactive;

  @override
  void dispose() {
    _mode.state.removeListener(_followRound);
    if (_mode case RelaxMode(:final celebrating)) {
      celebrating.removeListener(_celebrate);
    }
    _lifecycle.dispose();
    _accelerometer?.cancel();
    _banner?.dispose();
    super.dispose();
  }

  /// Asked for each time, as the full version may be bought during the round.
  Ads? get _ads => widget.purchases?.fullVersion ?? false ? null : widget.ads;

  // Before the round, so that Kết quả opens with the ad, or without its place
  // when there is none.
  void _loadBanner() {
    final ads = _ads;
    if (ads == null) return;
    _banner ??= ads.newBanner();
    _banner?.load();
  }

  /// The banner for Kết quả, which then disposes of it.
  Widget? _takeBanner() {
    final banner = _banner;
    if (banner == null ||
        banner.failed ||
        _ads == null ||
        MediaQuery.sizeOf(context).width <
            AppDialog.screenWidthFor(AppSize.bannerWidth)) {
      return null;
    }
    _banner = null;
    return AdSlot(
      banner: banner,
      purchases: widget.purchases,
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
    );
  }

  void _followRound() {
    _listenToAccelerometer();
    final finished = _mode.state.value == RoundState.finished;
    widget.screenAwake?.keep(!_mode.isPaused && !finished);
    if (_mode case ClassicMode(:final clock) when finished) {
      _showResult(clock.value);
    }
  }

  /// Every ring is counted in Relax: a chime, a light vibration and a burst of
  /// bubbles from each jet and peg.
  void _celebrate() {
    if (_mode case RelaxMode(:final celebrating) when celebrating.value) {
      widget.audio?.chime();
      widget.haptics?.light();
      final params = widget.params;
      [...params.jetXs, ...params.pegXs].forEach(_game.bubbles.burst);
    }
  }

  void _shuffle(RelaxMode mode) {
    _game.resetRings();
    mode.endCelebration();
  }

  /// Celebrates the round won in [time], keeps the time, and does what the
  /// player chose in Kết quả.
  Future<void> _showResult(Duration time) async {
    widget.audio?.win();
    widget.haptics?.strong();
    final mode = _mode is ColorMode ? RecordedMode.color : RecordedMode.classic;
    final storage = widget.storage;
    final isNewBest = storage?.submitTime(mode, time) ?? false;
    _ads?.roundCompleted();
    final choice = await showResultDialog(
      context,
      time: time,
      best: storage?.bestTime(mode),
      isNewBest: isNewBest,
      banner: _takeBanner(),
    );
    await _ads?.showAfterRound();
    if (!mounted) return;
    switch (choice) {
      case ResultChoice.restart:
        _restart();
      case ResultChoice.home:
        _leave();
    }
  }

  void _restart() {
    _game.restart();
    _loadBanner();
  }

  // Lets the screen turn off now, not in dispose: by then, after the fade, the
  // next round may already be open and keep it on.
  void _leave() {
    widget.screenAwake?.keep(false);
    Navigator.pop(context);
  }

  /// Stands the round still under Tạm dừng, and does what the player chose
  /// there.
  Future<void> _pause() async {
    if (_mode.isPaused || _mode.state.value == RoundState.finished) return;
    _mode.pause();
    final choice = await showPauseDialog(context);
    if (!mounted) return;
    switch (choice) {
      case PauseChoice.resume:
        _mode.resume();
      case PauseChoice.restart:
        _restart();
      case PauseChoice.quit:
        _leave();
    }
  }

  void _onParamsChanged() {
    _game.applyParams();
    _listenToAccelerometer();
    // The hint follows the tilt switch.
    setState(() {});
  }

  /// Whether the tilt of the phone can move the rings.
  bool get _tilts =>
      widget.params.tiltEnabled &&
      widget.accelerometer != null &&
      !_noAccelerometer;

  /// Listens to the accelerometer, or stops listening, as the app, the tilt
  /// switch and the round now ask.
  void _listenToAccelerometer() {
    if (_foreground && _tilts && !_mode.isPaused) {
      _accelerometer ??= widget.accelerometer?.listen(
        _game.setAccelerometer,
        onError: (_) {
          setState(() => _noAccelerometer = true);
          _stopAccelerometer();
        },
      );
    } else {
      _stopAccelerometer();
    }
  }

  void _stopAccelerometer() {
    _accelerometer?.cancel();
    _accelerometer = null;
    _game.clearAccelerometer();
  }

  @override
  Widget build(BuildContext context) {
    final params = widget.params;
    final tankOverlayBuilder = widget.tankOverlayBuilder;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _pause();
      },
      child: Scaffold(
        backgroundColor: AppColors.shellEdge,
        body: Shell(
          child: SafeArea(
            child: Column(
              children: [
                SizedBox(
                  height: AppLayout.hudHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.s4,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: AppIconButton(
                            icon: Icons.pause_rounded,
                            onPressed: _pause,
                          ),
                        ),
                        _RingCounter(
                          counted: _game.countedRings,
                          total: params.ringCount,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: switch (_mode) {
                            ClassicMode(:final clock) => _Clock(clock),
                            final RelaxMode mode => _ShuffleButton(
                              onPressed: () => _shuffle(mode),
                            ),
                            _ => null,
                          },
                        ),
                      ],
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
                        overlays: [
                          _Hint(
                            state: _mode.state,
                            tilts: _tilts,
                            matchesColors: _mode is ColorMode,
                          ),
                          ?tankOverlayBuilder?.call(_onParamsChanged),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: AppLayout.pumpZoneHeight,
                  child: ValueListenableBuilder(
                    valueListenable: _mode.state,
                    builder: (context, roundState, pumps) {
                      final paused = roundState == RoundState.paused;
                      return IgnorePointer(
                        ignoring: paused,
                        child: Opacity(
                          opacity: paused ? AppOpacity.pumpPaused : 1,
                          child: pumps,
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.s6,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _PumpButton(
                            key: const Key('pumpLeft'),
                            game: _game,
                            jetIndex: 0,
                          ),
                          _PumpButton(
                            key: const Key('pumpRight'),
                            game: _game,
                            jetIndex: 1,
                          ),
                        ],
                      ),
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

/// How many rings are counted, out of [total].
class _RingCounter extends StatelessWidget {
  const _RingCounter({required this.counted, required this.total});

  final ValueListenable<int> counted;
  final int total;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: counted,
    builder: (context, count, _) => _HudPill(text: '$count/$total'),
  );
}

/// The time of the round so far.
class _Clock extends StatelessWidget {
  const _Clock(this.time);

  final ValueListenable<Duration> time;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: time,
    builder: (context, now, _) =>
        _HudPill(text: clockText(now, AppLocalizations.of(context))),
  );
}

/// Scatters the rings again, in the place of the clock.
class _ShuffleButton extends StatelessWidget {
  const _ShuffleButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final shuffle = AppLocalizations.of(context).shuffle;
    return Pressable(
      onPressed: onPressed,
      builder: (context, pressed) => SizedBox(
        height: AppTouch.min,
        child: Center(
          widthFactor: 1,
          child: _HudPill(text: shuffle, pressed: pressed),
        ),
      ),
    );
  }
}

/// [text] on a pill of the HUD.
class _HudPill extends StatelessWidget {
  const _HudPill({required this.text, this.pressed = false});

  final String text;

  /// Whether a finger is down on a pill that is a button.
  final bool pressed;

  @override
  Widget build(BuildContext context) => Container(
    height: AppLayout.hudPillHeight,
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
    decoration: BoxDecoration(
      color: pressed
          ? Color.alphaBlend(AppColors.actionTint, AppColors.surface)
          : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Center(widthFactor: 1, child: Text(text, style: AppText.hud)),
  );
}

/// The tank seen through a rounded window, sunk into the shell. The frame is
/// outside the tank, so it hides no ring lying against a wall.
class _TankWindow extends StatelessWidget {
  const _TankWindow({
    required this.aspectRatio,
    required this.game,
    required this.overlays,
  });

  final double aspectRatio;
  final Widget game;

  /// What lies over the tank, from the bottom up.
  final List<Widget> overlays;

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
                ...overlays,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// What to do, in the middle of the tank while the round is ready.
class _Hint extends StatelessWidget {
  const _Hint({
    required this.state,
    required this.tilts,
    required this.matchesColors,
  });

  final ValueListenable<RoundState> state;

  /// Whether the tilt of the phone moves the rings.
  final bool tilts;

  /// Whether a ring counts only on the peg of its colour.
  final bool matchesColors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder(
      valueListenable: state,
      builder: (context, roundState, hint) {
        final ready = roundState == RoundState.ready;
        return AnimatedOpacity(
          opacity: ready ? 1 : 0,
          // A new round shows it at once.
          duration: ready ? Duration.zero : AppMotion.base,
          curve: AppMotion.baseCurve,
          child: hint,
        );
      },
      child: IgnorePointer(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.s4),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.s4,
                  vertical: AppSpace.s2,
                ),
                child: Text(
                  [
                    tilts ? l10n.hintPumpTilt : l10n.hintPump,
                    if (matchesColors) l10n.hintColor,
                  ].join('\n'),
                  style: AppText.body,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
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
  const _PumpButton({super.key, required this.game, required this.jetIndex});

  final RingToyGame game;
  final int jetIndex;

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

  @override
  Widget build(BuildContext context) => Listener(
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
