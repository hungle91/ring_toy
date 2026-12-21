import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'app.dart';
import 'game/physics_params.dart';
import 'services/audio.dart';
import 'services/haptics.dart';
import 'services/screen_awake.dart';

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
