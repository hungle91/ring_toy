import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'game/physics_params.dart';
import 'ui/game_screen.dart';
import 'ui/tuning_panel.dart';

// A compile-time constant, so a build without the flag drops the tuning panel.
const _tuning = bool.fromEnvironment('TUNING');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await lockPortrait();
  // The shell is drawn under the status and navigation bars.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(RingToyApp(params: PhysicsParams()));
}

Future<void> lockPortrait() =>
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

class RingToyApp extends StatelessWidget {
  const RingToyApp({super.key, required this.params});

  final PhysicsParams params;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Ring Toy',
    home: GameScreen(
      params: params,
      tankOverlayBuilder: _tuning
          ? (game) => TuningPanel(params: params, onChanged: game.applyParams)
          : null,
      showForceZones: _tuning,
    ),
  );
}
