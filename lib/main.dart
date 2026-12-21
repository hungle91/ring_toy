import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'game/physics_params.dart';
import 'game/tilt.dart';
import 'services/audio.dart';
import 'services/haptics.dart';
import 'services/screen_awake.dart';
import 'ui/game_screen.dart';
import 'ui/tuning_panel.dart';

// A compile-time constant, so a build without the flag drops the tuning panel.
const _tuning = bool.fromEnvironment('TUNING');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await lockPortrait();
  // The shell is drawn under the status and navigation bars.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(
    RingToyApp(
      params: PhysicsParams(),
      accelerometer: accelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).map((event) => (x: event.x, y: event.y)),
      audio: Audio(),
      haptics: Haptics(),
      screenAwake: ScreenAwake(),
    ),
  );
}

Future<void> lockPortrait() =>
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

class RingToyApp extends StatelessWidget {
  const RingToyApp({
    super.key,
    required this.params,
    this.accelerometer,
    this.audio,
    this.haptics,
    this.screenAwake,
  });

  final PhysicsParams params;

  /// See [GameScreen.accelerometer].
  final Stream<Xy>? accelerometer;

  /// See [GameScreen.audio].
  final Audio? audio;
  final Haptics? haptics;

  /// See [GameScreen.screenAwake].
  final ScreenAwake? screenAwake;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Ring Toy',
    home: GameScreen(
      params: params,
      accelerometer: accelerometer,
      audio: audio,
      haptics: haptics,
      screenAwake: screenAwake,
      tankOverlayBuilder: _tuning
          ? (onParamsChanged) =>
                TuningPanel(params: params, onChanged: onParamsChanged)
          : null,
      showForceZones: _tuning,
    ),
  );
}
