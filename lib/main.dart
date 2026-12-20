import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'game/physics_params.dart';
import 'ui/game_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await lockPortrait();
  runApp(RingToyApp(params: PhysicsParams()));
}

Future<void> lockPortrait() =>
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

class RingToyApp extends StatelessWidget {
  const RingToyApp({super.key, required this.params});

  final PhysicsParams params;

  @override
  Widget build(BuildContext context) =>
      MaterialApp(title: 'Ring Toy', home: GameScreen(params: params));
}
