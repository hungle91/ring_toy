import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/app.dart';
import 'package:ring_toy/game/physics_params.dart';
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

  testWidgets('the app has the tuning panel only when built with the TUNING '
      'flag', (tester) async {
    await tester.pumpWidget(RingToyApp(params: PhysicsParams()));
    await tester.pump();

    expect(find.bySemanticsLabel('Bơm trái'), findsOneWidget);
    expect(
      find.text('Chỉnh'),
      const bool.fromEnvironment('TUNING') ? findsOneWidget : findsNothing,
    );
  });
}
