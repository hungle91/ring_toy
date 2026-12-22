import 'package:material_ui/material_ui.dart';

import 'game/modes/color_mode.dart';
import 'game/modes/game_mode.dart';
import 'game/modes/relax_mode.dart';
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

// shortcut: --dart-define=MODE=relax or MODE=color opens that mode instead of
// Classic. Remove once the home screen opens the modes (#30).
GameMode? _modeOfBuild() => switch (const String.fromEnvironment('MODE')) {
  'relax' => RelaxMode(),
  'color' => ColorMode(),
  _ => null,
};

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
      mode: _modeOfBuild(),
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
