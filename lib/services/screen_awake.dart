import 'package:flutter/foundation.dart' show debugPrint;
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen from turning off while the player only tilts the phone,
/// which the system does not count as a touch.
class ScreenAwake {
  Future<void> keep(bool awake) async {
    try {
      await WakelockPlus.toggle(enable: awake);
    } catch (error) {
      debugPrint('Screen awake not changed: $error');
    }
  }
}
