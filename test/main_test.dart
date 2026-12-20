import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/main.dart';

void main() {
  test('locks the screen to portrait', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      calls.add(call);
      return null;
    });

    await lockPortrait();

    expect(
      calls.where((c) => c.method == 'SystemChrome.setPreferredOrientations'),
      [
        isMethodCall(
          'SystemChrome.setPreferredOrientations',
          arguments: ['DeviceOrientation.portraitUp'],
        ),
      ],
    );
  });
}
