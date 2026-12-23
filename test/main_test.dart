import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/app.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/game/ring_toy_game.dart';
import 'package:ring_toy/game/tilt.dart';
import 'package:ring_toy/main.dart';
import 'package:ring_toy/services/ads.dart';
import 'package:ring_toy/services/audio.dart';
import 'package:ring_toy/services/haptics.dart';
import 'package:ring_toy/services/purchases.dart';
import 'package:ring_toy/services/screen_awake.dart';
import 'package:ring_toy/services/settings.dart';
import 'package:ring_toy/services/storage.dart';
import 'package:ring_toy/ui/components/app_dialog.dart';
import 'package:ring_toy/ui/game_screen.dart';
import 'package:ring_toy/ui/settings_screen.dart';
import 'package:ring_toy/ui/tokens.dart';

import 'fakes.dart';
import 'game_loading.dart';

/// The app with the settings that the phone has stored.
Future<RingToyApp> app({
  Stream<Xy>? accelerometer,
  Audio? audio,
  Haptics? haptics,
  ScreenAwake? screenAwake,
  Purchases? purchases,
  Ads? ads,
  OpenUrl? openUrl,
}) async => RingToyApp(
  params: PhysicsParams(),
  settings: Settings(await Storage.load()),
  purchases: purchases,
  ads: ads,
  openUrl: openUrl,
  version: '1.2.3',
  accelerometer: accelerometer,
  audio: audio,
  haptics: haptics,
  screenAwake: screenAwake,
);

void main() {
  setUp(() => useStored({'settings_locale': 'vi'}));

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
    await tester.pumpWidget(await app());
    await tester.tap(find.text('Cổ điển'));
    await tester.pump();
    await tester.pump(AppMotion.base);

    expect(find.byKey(const Key('pumpLeft')), findsOneWidget);
    expect(
      find.text('Chỉnh'),
      const bool.fromEnvironment('TUNING') ? findsOneWidget : findsNothing,
    );
  });

  testWidgets('the text stays the same size whatever the phone asks for', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(await app());

    expect(tester.getSize(find.text('Ring Toy')).height, closeTo(34, 1));
  });

  testWidgets('the app opens on the home screen, and Thoát of a round comes '
      'back to it', (tester) async {
    await tester.pumpWidget(await app());
    await tester.tap(find.text('Thư giãn'));
    await tester.pump();
    await tester.pump(AppMotion.base);
    expect(find.text('Xáo lại'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pump();
    await tester.pump(AppMotion.base);
    await tester.tap(find.text('Thoát'));
    await tester.pumpAndSettle();

    expect(find.byType(GameScreen), findsNothing);
    expect(find.text('Thư giãn'), findsOneWidget);
  });

  testWidgets('the app sells the full version on the home screen and in the '
      'settings', (tester) async {
    final purchases = Purchases(FakeStore(), await Storage.load());
    await tester.pumpWidget(await app(purchases: purchases));
    await tester.pump();

    await tester.tap(find.text('Xếp màu'));
    await tester.pumpAndSettle();
    expect(find.byType(GameScreen), findsNothing);
    expect(find.byType(AppDialog), findsOneWidget);

    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Khôi phục giao dịch'), findsOneWidget);
  });

  testWidgets('a round opened while the last one still fades out keeps the '
      'screen awake', (tester) async {
    final screenAwake = FakeScreenAwake();
    await tester.pumpWidget(await app(screenAwake: screenAwake));
    await tester.tap(find.text('Cổ điển'));
    await tester.pump();
    await tester.pump(AppMotion.base);
    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pump();
    await tester.pump(AppMotion.base);
    await tester.tap(find.text('Thoát'));
    await tester.pump();
    await tester.pump(AppMotion.base ~/ 2);

    await tester.tap(find.text('Thư giãn'));
    await tester.pump();
    expect(find.byType(GameScreen, skipOffstage: false), findsNWidgets(2));
    for (var i = 0; i < 4; i++) {
      await tester.pump(AppMotion.base);
    }

    expect(find.byType(GameScreen), findsOneWidget);
    expect(screenAwake.kept, isTrue);
  });

  group('the full-screen ad', () {
    /// What the round of the [card] is given to show ads with.
    Future<Ads?> adsOf(
      WidgetTester tester,
      String card, {
      bool fullVersion = false,
    }) async {
      useStored({'settings_locale': 'vi', 'entitlement_full': fullVersion});
      final storage = await Storage.load();
      await tester.pumpWidget(
        await app(
          ads: Ads(FakeAdsSdk(), fullVersion: false, storage: storage),
          purchases: Purchases(FakeStore()..owned = fullVersion, storage),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(card));
      await tester.pump();
      await tester.pump(AppMotion.base);
      return tester.widget<GameScreen>(find.byType(GameScreen)).ads;
    }

    testWidgets('may follow a Classic round of the free version', (
      tester,
    ) async {
      expect(await adsOf(tester, 'Cổ điển'), isNotNull);
    });

    testWidgets('never follows a Relax round', (tester) async {
      expect(await adsOf(tester, 'Thư giãn'), isNull);
    });

    for (final card in ['Cổ điển', 'Xếp màu']) {
      testWidgets('never follows a $card round of the full version, even '
          'one bought after the app opened', (tester) async {
        expect(await adsOf(tester, card, fullVersion: true), isNull);
      });
    }
  });

  group('the settings screen', () {
    late StreamController<Xy> accelerometer;
    setUp(() => accelerometer = StreamController.broadcast());
    tearDown(() => accelerometer.close());

    /// Taps [switches] on the settings screen, goes back and opens Classic.
    Future<RingToyGame> playAfter(
      WidgetTester tester,
      List<String> switches, {
      FakeAudio? audio,
      FakeHaptics? haptics,
    }) async {
      await tester.pumpWidget(
        await app(
          accelerometer: accelerometer.stream,
          audio: audio,
          haptics: haptics,
        ),
      );
      await tester.tap(find.byIcon(Icons.settings_rounded));
      await tester.pumpAndSettle();
      for (final label in switches) {
        await tester.tap(find.text(label));
      }
      await tester.pump();
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cổ điển'));
      await tester.pump();
      await tester.pump(AppMotion.base);
      final game = tester
          .widget<GameWidget<RingToyGame>>(find.byType(GameWidget<RingToyGame>))
          .game!;
      await pumpUntilLoaded(tester, game);
      return game;
    }

    testWidgets('offers the privacy options of the ads and the legal texts', (
      tester,
    ) async {
      final sdk = FakeAdsSdk()..privacyOptions = true;
      final ads = Ads(sdk, fullVersion: false);
      await ads.start();
      final opened = <Uri>[];
      await tester.pumpWidget(
        await app(ads: ads, openUrl: (url) async => opened.add(url)),
      );
      await tester.tap(find.byIcon(Icons.settings_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tùy chọn quyền riêng tư'));
      await tester.tap(find.text('Điều khoản sử dụng'));

      expect(sdk.calls.last, 'showPrivacyOptionsForm');
      expect(opened, hasLength(1));
    });

    testWidgets('silences the round with Âm thanh, but keeps it vibrating', (
      tester,
    ) async {
      final audio = FakeAudio();
      final haptics = FakeHaptics();
      await playAfter(tester, ['Âm thanh'], audio: audio, haptics: haptics);

      await tester.tap(find.byKey(const Key('pumpLeft')));
      await tester.pump(const Duration(milliseconds: 16));

      expect(audio.played, isEmpty);
      expect(haptics.played, contains('light'));
    });

    testWidgets('stops the vibrations with Rung, but not the sounds', (
      tester,
    ) async {
      final audio = FakeAudio();
      final haptics = FakeHaptics();
      await playAfter(tester, ['Rung'], audio: audio, haptics: haptics);

      await tester.tap(find.byKey(const Key('pumpLeft')));
      await tester.pump(const Duration(milliseconds: 16));

      expect(audio.played, contains('bup'));
      expect(haptics.played, isEmpty);
    });

    testWidgets('keeps the gravity towards the tank floor without Nghiêng '
        'máy, and the hint does not mention the tilt', (tester) async {
      final game = await playAfter(tester, ['Nghiêng máy']);
      expect(find.text('Bấm để bơm'), findsOneWidget);
      expect(accelerometer.hasListener, isFalse);

      await tester.tap(find.byKey(const Key('pumpLeft')));
      accelerometer.add((x: 9.80665, y: 0));
      await tester.pump(const Duration(milliseconds: 16));

      expect(game.world.gravity, Vector2(0, game.params.gravity));
    });

    testWidgets('leaves the tilt on by default', (tester) async {
      final game = await playAfter(tester, []);
      expect(find.text('Bấm để bơm · Nghiêng để vòng trôi'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pumpLeft')));
      await tester.pump(const Duration(milliseconds: 16));
      accelerometer.add((x: 9.80665, y: 0));
      await tester.pump(const Duration(milliseconds: 16));

      expect(game.world.gravity.x, lessThan(0));
    });
  });
}
