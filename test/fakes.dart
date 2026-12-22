import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/services/audio.dart';
import 'package:ring_toy/services/haptics.dart';
import 'package:ring_toy/services/screen_awake.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Keeps the sounds it is asked to play, in order.
class FakeAudio implements Audio {
  final played = <String>[];
  final tachVolumes = <double>[];

  @override
  void bup() => played.add('bup');

  @override
  void tach(double volume) {
    played.add('tach');
    tachVolumes.add(volume);
  }

  @override
  void cach() => played.add('cach');

  @override
  void win() => played.add('win');

  @override
  void chime() => played.add('chime');
}

/// Keeps the vibrations it is asked to play, in order.
class FakeHaptics implements Haptics {
  final played = <String>[];

  @override
  void light() => played.add('light');

  @override
  void medium() => played.add('medium');

  @override
  void strong() => played.add('strong');
}

class FakeScreenAwake implements ScreenAwake {
  var kept = false;

  @override
  Future<void> keep(bool awake) async => kept = awake;
}

/// Makes [data] what the phone has stored.
void useStored([Map<String, Object> data = const {}]) {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData(data);
}

/// Records the calls to the platform, such as the one that leaves the app.
List<String> recordPlatformCalls(WidgetTester tester) {
  final calls = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    calls.add(call.method);
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return calls;
}
