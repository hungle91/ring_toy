import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/app.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/main.dart';
import 'package:ring_toy/ui/game_screen.dart';
import 'package:ring_toy/ui/tokens.dart';

import 'fakes.dart';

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
    await tester.tap(find.text('Cổ điển'));
    await tester.pump();
    await tester.pump(AppMotion.base);

    expect(find.bySemanticsLabel('Bơm trái'), findsOneWidget);
    expect(
      find.text('Chỉnh'),
      const bool.fromEnvironment('TUNING') ? findsOneWidget : findsNothing,
    );
  });

  testWidgets('the app opens on the home screen, and Thoát of a round comes '
      'back to it', (tester) async {
    await tester.pumpWidget(RingToyApp(params: PhysicsParams()));
    await tester.tap(find.text('Thư giãn'));
    await tester.pump();
    await tester.pump(AppMotion.base);
    expect(find.text('Xáo lại'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Tạm dừng'));
    await tester.pump();
    await tester.pump(AppMotion.base);
    await tester.tap(find.text('Thoát'));
    await tester.pumpAndSettle();

    expect(find.byType(GameScreen), findsNothing);
    expect(find.text('Thư giãn'), findsOneWidget);
  });

  testWidgets('a round opened while the last one still fades out keeps the '
      'screen awake', (tester) async {
    final screenAwake = FakeScreenAwake();
    await tester.pumpWidget(
      RingToyApp(params: PhysicsParams(), screenAwake: screenAwake),
    );
    await tester.tap(find.text('Cổ điển'));
    await tester.pump();
    await tester.pump(AppMotion.base);
    await tester.tap(find.bySemanticsLabel('Tạm dừng'));
    await tester.pump();
    await tester.pump(AppMotion.base);
    await tester.tap(find.text('Thoát'));
    await tester.pump();
    await tester.pump(AppMotion.base ~/ 2);

    await tester.tap(find.text('Thư giãn'));
    await tester.pump();
    expect(
      find.byType(GameScreen, skipOffstage: false),
      findsNWidgets(2),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(AppMotion.base);
    }

    expect(find.byType(GameScreen), findsOneWidget);
    expect(screenAwake.kept, isTrue);
  });
}
