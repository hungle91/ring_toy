import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'app.dart';
import 'game/physics_params.dart';
import 'services/audio.dart';
import 'services/haptics.dart';
import 'services/purchases.dart';
import 'services/screen_awake.dart';
import 'services/settings.dart';
import 'services/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await lockPortrait();
  // The shell is drawn under the status and navigation bars.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final storage = await Storage.load();
  final info = await PackageInfo.fromPlatform();
  runApp(
    RingToyApp(
      params: PhysicsParams(),
      accelerometer: accelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).map((event) => (x: event.x, y: event.y)),
      audio: Audio(),
      haptics: Haptics(),
      screenAwake: ScreenAwake(),
      storage: storage,
      purchases: Purchases(InAppPurchase.instance, storage),
      settings: Settings(storage),
      version: info.version,
    ),
  );
}

Future<void> lockPortrait() =>
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
