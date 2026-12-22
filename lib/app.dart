import 'package:material_ui/material_ui.dart';

import 'game/physics_params.dart';
import 'game/tilt.dart';
import 'services/audio.dart';
import 'services/haptics.dart';
import 'services/screen_awake.dart';
import 'services/settings.dart';
import 'services/storage.dart';
import 'ui/game_screen.dart';
import 'ui/theme.dart';
import 'ui/tuning_panel.dart';

// A compile-time constant, so a build without the flag drops the tuning panel.
const _tuning = bool.fromEnvironment('TUNING');

class RingToyApp extends StatelessWidget {
  const RingToyApp({
    super.key,
    required this.params,
    this.accelerometer,
    this.audio,
    this.haptics,
    this.screenAwake,
    this.storage,
    this.settings,
  });

  final PhysicsParams params;

  /// See [GameScreen.accelerometer].
  final Stream<Xy>? accelerometer;

  /// See [GameScreen.audio].
  final Audio? audio;
  final Haptics? haptics;

  /// See [GameScreen.screenAwake].
  final ScreenAwake? screenAwake;

  /// The records and the settings kept on the phone. Absent in tests that need
  /// neither.
  final Storage? storage;
  final Settings? settings;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Ring Toy',
    theme: buildTheme(),
    home: GameScreen(
      params: params,
      accelerometer: accelerometer,
      audio: audio,
      haptics: haptics,
      screenAwake: screenAwake,
      storage: storage,
      tankOverlayBuilder: _tuning
          ? (onParamsChanged) =>
                TuningPanel(params: params, onChanged: onParamsChanged)
          : null,
      showForceZones: _tuning,
    ),
  );
}
