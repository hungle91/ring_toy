import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/app.dart';
import 'package:ring_toy/l10n/app_localizations.dart';
import 'package:ring_toy/game/modes/color_mode.dart';
import 'package:ring_toy/game/modes/game_mode.dart';
import 'package:ring_toy/game/modes/relax_mode.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/game/ring_toy_game.dart';
import 'package:ring_toy/game/tilt.dart';
import 'package:ring_toy/services/ads.dart';
import 'package:ring_toy/services/purchases.dart';
import 'package:ring_toy/services/storage.dart';
import 'package:ring_toy/ui/components/ad_slot.dart';
import 'package:ring_toy/ui/components/app_button.dart';
import 'package:ring_toy/ui/components/app_dialog.dart';
import 'package:ring_toy/ui/components/pressable.dart';
import 'package:ring_toy/ui/game_screen.dart';
import 'package:ring_toy/ui/tokens.dart';
import 'package:ring_toy/ui/tuning_panel.dart';

import 'fakes.dart';
import 'game_loading.dart';

const frame = Duration(milliseconds: 16);

const _pageBelow = Text('page below');

/// Opens [screen] over another page, as the home screen does.
Future<RingToyGame> pumpScreen(WidgetTester tester, GameScreen screen) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      localizationsDelegates: localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      key: UniqueKey(),
      onGenerateRoute: (_) => null,
      onGenerateInitialRoutes: (_) => [
        MaterialPageRoute(builder: (_) => _pageBelow),
        MaterialPageRoute(builder: (_) => screen),
      ],
    ),
  );
  final game = tester
      .widget<GameWidget<RingToyGame>>(find.byType(GameWidget<RingToyGame>))
      .game!;
  await pumpUntilLoaded(tester, game);
  return game;
}

final _clockTexts = find.textContaining(RegExp(r'^\d+:\d\d,\d$'));

/// The time on the HUD clock.
String clock(WidgetTester tester) => tester.widget<Text>(_clockTexts).data!;

double hintOpacity(WidgetTester tester, String hint) => tester
    .widget<FadeTransition>(
      find
          .ancestor(of: find.text(hint), matching: find.byType(FadeTransition))
          .first,
    )
    .opacity
    .value;

Future<void> playFor(WidgetTester tester, int frames) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(frame);
  }
}

Future<void> openPause(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.pause_rounded));
  await tester.pump();
  await tester.pump(AppMotion.base);
}

Future<void> choose(WidgetTester tester, String button) async {
  await tester.tap(find.text(button));
  await tester.pump();
  await tester.pump(AppMotion.base);
  // The route goes in the frame after its exit transition ends.
  await tester.pump(frame);
}

/// Presses the back button of Android, and waits out the dialog transition
/// that it starts.
Future<void> pressBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pump();
  await tester.pump(AppMotion.base);
  await tester.pump(frame);
}

void main() {
  testWidgets('without a tank overlay there is no tuning button', (
    tester,
  ) async {
    await pumpScreen(tester, GameScreen(params: PhysicsParams()));

    expect(find.text('Chỉnh'), findsNothing);
    expect(find.byKey(const Key('pumpLeft')), findsOneWidget);
    expect(find.byKey(const Key('pumpRight')), findsOneWidget);
  });

  testWidgets('the HUD shows the counted rings', (tester) async {
    final game = await pumpScreen(tester, GameScreen(params: PhysicsParams()));

    expect(find.text('0/10'), findsOneWidget);

    game.countedRings.value = 7;
    await tester.pump();

    expect(find.text('7/10'), findsOneWidget);
  });

  testWidgets('the HUD clock stays at 0:00,0 until the first pump, then runs', (
    tester,
  ) async {
    await pumpScreen(tester, GameScreen(params: PhysicsParams()));
    for (var i = 0; i < 60; i++) {
      await tester.pump(frame);
    }
    expect(find.text('0:00,0'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pumpLeft')));
    // 1.28 s.
    for (var i = 0; i < 80; i++) {
      await tester.pump(frame);
    }

    expect(find.text('0:01,2'), findsOneWidget);
  });

  testWidgets('the hint shows while the round is ready, fades at the first '
      'pump and comes back with Chơi lại of Tạm dừng', (tester) async {
    const hint = 'Bấm để bơm · Nghiêng để vòng trôi';
    final accelerometer = StreamController<Xy>.broadcast();
    addTearDown(accelerometer.close);
    await pumpScreen(
      tester,
      GameScreen(params: PhysicsParams(), accelerometer: accelerometer.stream),
    );
    expect(hintOpacity(tester, hint), greaterThan(0));

    await tester.tap(find.byKey(const Key('pumpLeft')));
    await tester.pump(frame);
    // Still fading.
    expect(hintOpacity(tester, hint), greaterThan(0));
    await tester.pump(AppMotion.base);
    expect(hintOpacity(tester, hint), 0);

    await openPause(tester);
    await choose(tester, 'Chơi lại');
    expect(hintOpacity(tester, hint), greaterThan(0));
  });

  testWidgets('the hint only says Bấm để bơm while the tilt is off', (
    tester,
  ) async {
    const hint = 'Bấm để bơm';
    final accelerometer = StreamController<Xy>.broadcast();
    addTearDown(accelerometer.close);

    await pumpScreen(tester, GameScreen(params: PhysicsParams()));
    expect(hintOpacity(tester, hint), greaterThan(0));

    await pumpScreen(
      tester,
      GameScreen(
        key: UniqueKey(),
        params: PhysicsParams()..tiltEnabled = false,
        accelerometer: accelerometer.stream,
      ),
    );
    expect(hintOpacity(tester, hint), greaterThan(0));

    await pumpScreen(
      tester,
      GameScreen(
        key: UniqueKey(),
        params: PhysicsParams(),
        accelerometer: accelerometer.stream,
      ),
    );
    accelerometer.addError(Exception('NO_SENSOR'));
    await tester.pump();
    expect(hintOpacity(tester, hint), greaterThan(0));
  });

  testWidgets('the open tuning panel leaves the pump and pause buttons in '
      'reach', (tester) async {
    final params = PhysicsParams();
    await pumpScreen(
      tester,
      GameScreen(
        params: params,
        tankOverlayBuilder: (onParamsChanged) =>
            TuningPanel(params: params, onChanged: onParamsChanged),
      ),
    );

    await tester.tap(find.text('Chỉnh'));
    await tester.pump();

    expect(find.byType(Slider), findsWidgets);
    expect(find.byKey(const Key('pumpLeft')).hitTestable(), findsOneWidget);
    expect(find.byKey(const Key('pumpRight')).hitTestable(), findsOneWidget);
    expect(find.byIcon(Icons.pause_rounded).hitTestable(), findsOneWidget);
  });

  testWidgets('the position sliders of the tuning panel move a jet and a peg '
      'in the tank', (tester) async {
    final params = PhysicsParams()..ringCount = 1;
    final game = await pumpScreen(
      tester,
      GameScreen(
        params: params,
        tankOverlayBuilder: (onParamsChanged) =>
            TuningPanel(params: params, onChanged: onParamsChanged),
      ),
    );
    final ring = game.rings.single;
    final middle = params.tankWidth / 2;
    // Between the pegs, out of reach of both jets.
    ring.moveTo(Vector2(middle, params.lyingRingY));
    await tester.tap(find.text('Chỉnh'));
    await tester.pump();

    Future<void> slideToTheMiddle(String name) async {
      final slider = find.descendant(
        of: find.byKey(ValueKey(name)),
        matching: find.byType(Slider),
      );
      await tester.ensureVisible(slider);
      await tester.pump();
      await tester.tap(slider);
      await tester.pump();
    }

    await slideToTheMiddle('jetXs[0]');
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('pumpLeft'))),
    );
    for (var i = 0; i < 30; i++) {
      await tester.pump(frame);
    }
    await gesture.up();
    expect(params.lyingRingY - ring.body.position.y, greaterThan(1));

    await slideToTheMiddle('pegXs[0]');
    expect(game.pegs[0].body.position.x, closeTo(middle, 0.1));
  });

  testWidgets('holding Bơm trái in hold-to-spray mode lifts the ring until '
      'the button is let go', (tester) async {
    final params = PhysicsParams()
      ..floorSlopeDegrees = 0
      ..floorFriction = 0.3
      ..holdToSpray = true
      ..ringCount = 1;
    final game = await pumpScreen(tester, GameScreen(params: params));
    final ring = game.rings.single;
    ring.moveTo(Vector2(params.jetXs[0], params.lyingRingY));
    final restingY = ring.body.position.y;

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('pumpLeft'))),
    );
    for (var i = 0; i < 60; i++) {
      await tester.pump(frame);
    }
    // One pulse lifts the ring 5 to 6 units.
    expect(restingY - ring.body.position.y, greaterThan(10));

    await gesture.up();
    for (var i = 0; i < 600; i++) {
      await tester.pump(frame);
    }
    expect(ring.body.position.y, closeTo(restingY, 0.05));
  });

  testWidgets('Chơi lại of Tạm dừng scatters the rings again and sets the '
      'clock back to zero until the next first pump', (tester) async {
    final game = await pumpScreen(tester, GameScreen(params: PhysicsParams()));
    List<double> xs() => [for (final ring in game.rings) ring.body.position.x];
    await tester.tap(find.byKey(const Key('pumpLeft')));
    for (var i = 0; i < 30; i++) {
      await tester.pump(frame);
    }
    final before = xs();

    await openPause(tester);
    await choose(tester, 'Chơi lại');
    await playFor(tester, 30);

    expect(xs(), isNot(before));
    expect(find.text('0:00,0'), findsOneWidget);
  });

  testWidgets('both pump buttons can be pressed at the same time', (
    tester,
  ) async {
    final params = PhysicsParams()..ringCount = 2;
    final game = await pumpScreen(tester, GameScreen(params: params));
    for (final (index, ring) in game.rings.indexed) {
      ring.moveTo(Vector2(params.jetXs[index], params.lyingRingY));
    }

    final left = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('pumpLeft'))),
      pointer: 1,
    );
    final right = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('pumpRight'))),
      pointer: 2,
    );
    for (var i = 0; i < 30; i++) {
      await tester.pump(frame);
    }
    await left.up();
    await right.up();

    for (final ring in game.rings) {
      expect(params.lyingRingY - ring.body.position.y, greaterThan(1));
    }
  });

  testWidgets('each pump button is at least as big as the pump '
      'touch target', (tester) async {
    await pumpScreen(tester, GameScreen(params: PhysicsParams()));

    for (final key in ['pumpLeft', 'pumpRight']) {
      final button = find.byKey(Key(key));
      final size = tester.getSize(button);
      expect(size.width, greaterThanOrEqualTo(AppTouch.pump));
      expect(size.height, greaterThanOrEqualTo(AppTouch.pump));
    }
  });

  testWidgets('Bơm trái stays down in hold-to-spray mode until the last of '
      'two fingers on it lifts', (tester) async {
    final params = PhysicsParams()
      ..floorSlopeDegrees = 0
      ..floorFriction = 0.3
      ..holdToSpray = true
      ..ringCount = 1;
    final game = await pumpScreen(tester, GameScreen(params: params));
    final ring = game.rings.single;
    ring.moveTo(Vector2(params.jetXs[0], params.lyingRingY));
    final restingY = ring.body.position.y;
    final button = tester.getCenter(find.byKey(const Key('pumpLeft')));

    final first = await tester.startGesture(button, pointer: 1);
    final second = await tester.startGesture(button, pointer: 2);
    await first.up();
    for (var i = 0; i < 60; i++) {
      await tester.pump(frame);
    }
    expect(restingY - ring.body.position.y, greaterThan(10));

    await second.up();
    for (var i = 0; i < 600; i++) {
      await tester.pump(frame);
    }
    expect(ring.body.position.y, closeTo(restingY, 0.05));
  });

  group('Tạm dừng', () {
    testWidgets('opens from the pause button over a round that stands still '
        'until Tiếp tục, and a tap beside it does not close it', (
      tester,
    ) async {
      await pumpScreen(tester, GameScreen(params: PhysicsParams()));
      await tester.tap(find.byKey(const Key('pumpLeft')));
      await playFor(tester, 60);

      await openPause(tester);
      final pausedAt = clock(tester);
      expect(find.text('Tiếp tục'), findsOneWidget);
      expect(find.text('Chơi lại'), findsOneWidget);
      expect(find.text('Thoát'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await playFor(tester, 60);
      expect(find.text('Tiếp tục'), findsOneWidget);
      expect(clock(tester), pausedAt);

      await choose(tester, 'Tiếp tục');
      expect(find.text('Tiếp tục'), findsNothing);
      await playFor(tester, 60);
      expect(clock(tester), isNot(pausedAt));
    });

    testWidgets('dims the pump buttons and lets no touch reach them', (
      tester,
    ) async {
      await pumpScreen(tester, GameScreen(params: PhysicsParams()));
      final leftPump = find.byKey(const Key('pumpLeft'));
      double opacity() => tester
          .widget<Opacity>(
            find.ancestor(of: leftPump, matching: find.byType(Opacity)).first,
          )
          .opacity;
      bool ignored() => tester
          .widget<IgnorePointer>(
            find
                .ancestor(of: leftPump, matching: find.byType(IgnorePointer))
                .first,
          )
          .ignoring;

      await openPause(tester);
      expect(opacity(), AppOpacity.pumpPaused);
      expect(ignored(), isTrue);

      await choose(tester, 'Tiếp tục');
      expect(opacity(), 1);
      expect(ignored(), isFalse);
    });

    testWidgets('Thoát goes back to the page below', (tester) async {
      await pumpScreen(tester, GameScreen(params: PhysicsParams()));

      await openPause(tester);
      await choose(tester, 'Thoát');
      await tester.pumpAndSettle();

      expect(find.byType(GameScreen), findsNothing);
      expect(find.byWidget(_pageBelow), findsOneWidget);
    });

    testWidgets('opens from the back button of Android, which then resumes '
        'the round', (tester) async {
      await pumpScreen(tester, GameScreen(params: PhysicsParams()));
      await tester.tap(find.byKey(const Key('pumpLeft')));
      await playFor(tester, 60);

      await pressBack(tester);
      final pausedAt = clock(tester);
      expect(find.text('Tiếp tục'), findsOneWidget);

      await pressBack(tester);
      expect(find.text('Tiếp tục'), findsNothing);
      await playFor(tester, 60);
      expect(clock(tester), isNot(pausedAt));
    });
  });

  group('Kết quả', () {
    // The test font is much wider than Nunito.
    setUpAll(
      () => (FontLoader(
        AppText.family,
      )..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load(),
    );
    setUp(useStored);

    /// Opens a screen with one ring and wins its round, up to the frame in
    /// which Kết quả opens.
    Future<RingToyGame> win(
      WidgetTester tester, {
      GameMode? mode,
      Storage? storage,
      FakeAudio? audio,
      FakeHaptics? haptics,
      FakeScreenAwake? screenAwake,
      Purchases? purchases,
      Ads? ads,
    }) async {
      final params = PhysicsParams()..ringCount = 1;
      final game = await pumpScreen(
        tester,
        GameScreen(
          params: params,
          mode: mode,
          storage: storage,
          audio: audio,
          haptics: haptics,
          screenAwake: screenAwake,
          purchases: purchases,
          ads: ads,
        ),
      );
      game.rings.single.moveTo(
        Vector2(params.pegXs[0], params.tankHeight - params.rimRadius - 1),
      );
      // The right jet does not reach the ring.
      await tester.tap(find.byKey(const Key('pumpRight')));
      for (var i = 0; i < 60 && game.countedRings.value == 0; i++) {
        await tester.pump(frame);
      }
      expect(game.countedRings.value, 1);
      await tester.pump();
      return game;
    }

    /// The best time that Classic starts with.
    Future<Storage> storageWithBest(int ms) {
      useStored({'best_time_classic_ms': ms});
      return Storage.load();
    }

    String timeInDialog(WidgetTester tester) => tester
        .widget<Text>(
          find.descendant(of: find.byType(AppDialog), matching: _clockTexts),
        )
        .data!;

    String clockBehind(WidgetTester tester) =>
        tester.widgetList<Text>(_clockTexts).first.data!;

    testWidgets('opens on the win with the win jingle and one strong '
        'vibration', (tester) async {
      final audio = FakeAudio();
      final haptics = FakeHaptics();
      await win(tester, audio: audio, haptics: haptics);
      await playFor(tester, 60);

      expect(audio.played.where((sound) => sound == 'win'), hasLength(1));
      expect(haptics.played.where((buzz) => buzz == 'strong'), hasLength(1));
      // A later vibration would cut the strong one off.
      expect(haptics.played.last, 'strong');
      expect(find.byType(AppDialog), findsOneWidget);
      expect(timeInDialog(tester), clockBehind(tester));
    });

    testWidgets('of the first win shows the time as a new record and keeps '
        'it', (tester) async {
      final storage = await Storage.load();
      await win(tester, storage: storage);

      final time = timeInDialog(tester);
      expect(find.text('Kỷ lục mới!'), findsOneWidget);
      expect(find.text('Kỷ lục $time'), findsOneWidget);
      final reopened = await Storage.load();
      expect(reopened.bestTime(RecordedMode.classic), isNotNull);
      expect(
        reopened.bestTime(RecordedMode.classic),
        storage.bestTime(RecordedMode.classic),
      );
    });

    testWidgets('of a faster round shows the badge and the new record', (
      tester,
    ) async {
      final storage = await storageWithBest(58700);
      await win(tester, storage: storage);

      expect(find.text('Kỷ lục mới!'), findsOneWidget);
      expect(find.text('Kỷ lục ${timeInDialog(tester)}'), findsOneWidget);
      expect(
        storage.bestTime(RecordedMode.classic)!,
        lessThan(const Duration(seconds: 2)),
      );
    });

    testWidgets('of the colour mode keeps a record of its own', (tester) async {
      final storage = await storageWithBest(100);
      await win(tester, mode: ColorMode(), storage: storage);

      expect(find.text('Kỷ lục mới!'), findsOneWidget);
      expect(find.text('Kỷ lục ${timeInDialog(tester)}'), findsOneWidget);
      expect(storage.bestTime(RecordedMode.color), isNotNull);
      expect(
        storage.bestTime(RecordedMode.classic),
        const Duration(milliseconds: 100),
      );
    });

    testWidgets('of a slower round shows the old record without the badge', (
      tester,
    ) async {
      final storage = await storageWithBest(100);
      await win(tester, storage: storage);

      expect(find.text('Kỷ lục mới!'), findsNothing);
      expect(find.text('Kỷ lục 0:00,1'), findsOneWidget);
      expect(
        storage.bestTime(RecordedMode.classic),
        const Duration(milliseconds: 100),
      );
    });

    testWidgets('stays under a tap beside it, and Chơi lại readies a new '
        'round', (tester) async {
      final game = await win(tester);
      await tester.pump(AppMotion.pop);
      await tester.tapAt(const Offset(10, 10));
      await playFor(tester, 30);
      expect(find.byType(AppDialog), findsOneWidget);

      await choose(tester, 'Chơi lại');

      expect(find.byType(AppDialog), findsNothing);
      expect(clock(tester), '0:00,0');
      expect(game.countedRings.value, 0);
    });

    testWidgets('goes back to the page below with Màn hình chính', (
      tester,
    ) async {
      await win(tester);
      await tester.pump(AppMotion.pop);

      await choose(tester, 'Màn hình chính');
      await tester.pumpAndSettle();

      expect(find.byType(GameScreen), findsNothing);
      expect(find.byWidget(_pageBelow), findsOneWidget);
    });

    testWidgets('goes back with the back button of Android too', (
      tester,
    ) async {
      await win(tester);
      await tester.pump(AppMotion.pop);

      await pressBack(tester);
      await tester.pumpAndSettle();

      expect(find.byType(GameScreen), findsNothing);
      expect(find.byWidget(_pageBelow), findsOneWidget);
    });

    group('with a full-screen ad due', () {
      late FakeAdsSdk sdk;
      late Completer<void> closed;

      Future<Ads> adsDue() async {
        useStored({'rounds_completed': 2});
        closed = Completer<void>();
        sdk = FakeAdsSdk()..interstitialClosed = closed.future;
        final ads = Ads(sdk, fullVersion: false, storage: await Storage.load());
        await ads.start();
        return ads;
      }

      testWidgets('Chơi lại readies the new round only once the ad is '
          'closed', (tester) async {
        final game = await win(tester, ads: await adsDue());
        await tester.pump(AppMotion.pop);
        expect(sdk.calls, isNot(contains('showInterstitial')));

        await choose(tester, 'Chơi lại');
        expect(sdk.calls, contains('showInterstitial'));
        expect(game.countedRings.value, 1);

        await pressBack(tester);
        expect(find.byType(AppDialog), findsNothing);

        closed.complete();
        await tester.pump();
        expect(game.countedRings.value, 0);
        expect(clock(tester), '0:00,0');
      });

      testWidgets('Màn hình chính leaves only once the ad is closed', (
        tester,
      ) async {
        await win(tester, ads: await adsDue());
        await tester.pump(AppMotion.pop);

        await choose(tester, 'Màn hình chính');
        await tester.pump(AppMotion.base);
        expect(sdk.calls, contains('showInterstitial'));
        expect(find.byType(GameScreen), findsOneWidget);

        closed.complete();
        await tester.pumpAndSettle();
        expect(find.byType(GameScreen), findsNothing);
      });

      testWidgets('a player who comes to own the full version before leaving '
          'Kết quả goes on at once', (tester) async {
        final ads = await adsDue();
        final store = FakeStore();
        final purchases = Purchases(store, await Storage.load());
        addTearDown(purchases.dispose);
        final game = await win(tester, purchases: purchases, ads: ads);
        await tester.pump(AppMotion.pop);

        store.owned = true;
        await purchases.restore();
        await tester.pump();
        await choose(tester, 'Chơi lại');

        expect(sdk.calls, isNot(contains('showInterstitial')));
        expect(game.countedRings.value, 0);
      });
    });

    testWidgets('pops the badge up', (tester) async {
      final storage = await Storage.load();
      double badgeWidth() => tester.getRect(find.text('Kỷ lục mới!')).width;

      await win(tester, storage: storage);
      final starting = badgeWidth();
      await tester.pump(AppMotion.pop);
      final full = badgeWidth();
      expect(starting, lessThan(full));
    });

    testWidgets('lets the screen turn off until the next round', (
      tester,
    ) async {
      final screenAwake = FakeScreenAwake();
      await win(tester, screenAwake: screenAwake);
      expect(screenAwake.kept, isFalse);

      await tester.pump(AppMotion.pop);
      await choose(tester, 'Chơi lại');
      expect(screenAwake.kept, isTrue);
    });

    group('has a banner', () {
      Future<(FakeAdsSdk, Ads)> startAds() async {
        final sdk = FakeAdsSdk();
        final ads = Ads(sdk, fullVersion: false);
        await ads.start();
        return (sdk, ads);
      }

      void useWidth(WidgetTester tester, double width) {
        tester.view
          ..physicalSize = Size(width, 640)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
      }

      Rect cardRect(WidgetTester tester) => tester.getRect(
        find
            .descendant(
              of: find.byType(AppDialog),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );

      Finder home() => find.widgetWithText(AppButton, 'Màn hình chính');

      testWidgets('in the card, 24 under the last button, on a small phone', (
        tester,
      ) async {
        useWidth(tester, 360);
        final (sdk, ads) = await startAds();
        await win(tester, storage: await Storage.load(), ads: ads);
        await tester.pump(AppMotion.pop);
        final before = tester.getRect(home());

        sdk.banners.single.succeed();
        await tester.pump();
        await tester.pump();

        final ad = tester.getRect(find.byWidget(sdk.banners.single.view));
        final card = cardRect(tester);
        expect(ad.size, const Size(320, 50));
        expect(ad.top - tester.getRect(home()).bottom, 24);
        expect(card.expandToInclude(ad), card);
        expect(card.top, greaterThanOrEqualTo(16));
        expect(card.bottom, lessThanOrEqualTo(640 - 16));
        expect(tester.getRect(home()), before);
      });

      testWidgets('whose place stays when the ad fails under the open '
          'dialog', (tester) async {
        final (sdk, ads) = await startAds();
        await win(tester, ads: ads);
        await tester.pump(AppMotion.pop);
        final before = tester.getRect(home());

        sdk.banners.single.fail();
        await tester.pump();
        await tester.pump();

        expect(tester.getRect(home()), before);
      });

      testWidgets('but no place for one that has failed already', (
        tester,
      ) async {
        final (sdk, ads) = await startAds();
        sdk.noAds = true;
        await win(tester, ads: ads);

        expect(sdk.banners, hasLength(1));
        expect(find.byType(AppDialog), findsOneWidget);
        expect(find.byType(AdSlot), findsNothing);
      });

      testWidgets('but not on a screen too narrow for it', (tester) async {
        useWidth(tester, 351);
        final (_, ads) = await startAds();
        await win(tester, ads: ads);

        expect(find.byType(AppDialog), findsOneWidget);
        expect(find.byType(AdSlot), findsNothing);
      });

      testWidgets('that is new in each round, and not on the play screen '
          'before the round is won', (tester) async {
        final (sdk, ads) = await startAds();
        await win(tester, ads: ads);
        await tester.pump(AppMotion.pop);
        sdk.banners.single.succeed();
        await tester.pump();
        await tester.pump();

        await choose(tester, 'Chơi lại');

        expect(find.byType(AdSlot), findsNothing);
        expect(sdk.banners, hasLength(2));
        expect(sdk.banners.first.disposed, isTrue);
        expect(sdk.banners.last.disposed, isFalse);
      });

      testWidgets('but none for a player who comes to own the full version '
          'during the round', (tester) async {
        final store = FakeStore();
        final purchases = Purchases(store, await Storage.load());
        addTearDown(purchases.dispose);
        final (_, ads) = await startAds();
        await win(tester, purchases: purchases, ads: ads);
        expect(tester.getSize(find.byType(AdSlot)).height, greaterThan(0));

        store.owned = true;
        await purchases.restore();
        await tester.pump();
        await tester.pump();

        expect(tester.getSize(find.byType(AdSlot)).height, 0);
      });

      testWidgets('that is given back when the player quits the round', (
        tester,
      ) async {
        final (sdk, ads) = await startAds();
        await pumpScreen(tester, GameScreen(params: PhysicsParams(), ads: ads));
        sdk.banners.single.succeed();
        await tester.pump();

        await tester.pumpWidget(const SizedBox());

        expect(sdk.banners.single.disposed, isTrue);
      });
    });
  });

  // The app passes through every state on its way to the background and
  // back.
  const toBackground = [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  const toForeground = [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ];

  Future<void> pass(WidgetTester tester, List<AppLifecycleState> states) {
    states.forEach(tester.binding.handleAppLifecycleStateChanged);
    return tester.pump();
  }

  group('Thư giãn', () {
    /// Opens Relax with one ring and gets it counted.
    Future<RingToyGame> countAll(
      WidgetTester tester,
      RelaxMode mode, {
      FakeAudio? audio,
      FakeHaptics? haptics,
    }) async {
      final params = PhysicsParams()..ringCount = 1;
      final game = await pumpScreen(
        tester,
        GameScreen(params: params, mode: mode, audio: audio, haptics: haptics),
      );
      game.rings.single.moveTo(
        Vector2(params.pegXs[0], params.tankHeight - params.rimRadius - 1),
      );
      // The right jet does not reach the ring.
      await tester.tap(find.byKey(const Key('pumpRight')));
      for (var i = 0; i < 60 && game.countedRings.value == 0; i++) {
        await tester.pump(frame);
      }
      expect(game.countedRings.value, 1);
      return game;
    }

    testWidgets('has Xáo lại in the place of the clock, big enough to touch', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        GameScreen(params: PhysicsParams(), mode: RelaxMode()),
      );

      expect(_clockTexts, findsNothing);
      expect(find.text('Xáo lại'), findsOneWidget);
      final size = tester.getSize(find.byType(Pressable).last);
      expect(size.width, greaterThanOrEqualTo(AppTouch.min));
      expect(size.height, greaterThanOrEqualTo(AppTouch.min));
    });

    testWidgets('celebrates all rings with one chime, a light vibration and '
        'bubbles, then scatters them without a dialog', (tester) async {
      final audio = FakeAudio();
      final haptics = FakeHaptics();
      final mode = RelaxMode();
      final game = await countAll(tester, mode, audio: audio, haptics: haptics);

      expect(haptics.played.last, 'light');
      // Eight from the pump, and eight from each jet and peg.
      expect(game.bubbles.positions.length, greaterThan(8));

      await playFor(tester, 240);

      expect(audio.played.where((sound) => sound == 'chime'), hasLength(1));
      expect(audio.played, isNot(contains('win')));
      expect(haptics.played, isNot(contains('strong')));
      expect(find.byType(AppDialog), findsNothing);
      expect(game.countedRings.value, 0);
      expect(mode.state.value, RoundState.playing);
    });

    testWidgets('scatters the rings at once with Xáo lại, even during the '
        'celebration, and plays on', (tester) async {
      final mode = RelaxMode();
      final game = await countAll(tester, mode);
      expect(mode.celebrating.value, isTrue);

      await tester.tap(find.text('Xáo lại'));
      await tester.pump(frame);

      expect(game.countedRings.value, 0);
      expect(mode.celebrating.value, isFalse);
      expect(mode.state.value, RoundState.playing);
      expect(game.rings.single.opacity, 1);
    });

    testWidgets('stays ready with Xáo lại before the first pump', (
      tester,
    ) async {
      final mode = RelaxMode();
      final game = await pumpScreen(
        tester,
        GameScreen(params: PhysicsParams(), mode: mode),
      );
      final before = [for (final ring in game.rings) ring.body.position.x];

      await tester.tap(find.text('Xáo lại'));
      await tester.pump(frame);

      expect([
        for (final ring in game.rings) ring.body.position.x,
      ], isNot(before));
      expect(mode.state.value, RoundState.ready);
    });
  });

  testWidgets('the hint tells the rule of the colours only in the colour '
      'mode', (tester) async {
    await pumpScreen(tester, GameScreen(params: PhysicsParams()));
    expect(find.text('Bấm để bơm'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pumpScreen(
      tester,
      GameScreen(params: PhysicsParams(), mode: ColorMode()),
    );
    expect(find.text('Bấm để bơm\nVòng vào cọc cùng màu'), findsOneWidget);
  });

  testWidgets('keeps the screen awake while the play screen is open', (
    tester,
  ) async {
    final screenAwake = FakeScreenAwake();
    await pumpScreen(
      tester,
      GameScreen(params: PhysicsParams(), screenAwake: screenAwake),
    );
    expect(screenAwake.kept, isTrue);

    await openPause(tester);
    await choose(tester, 'Thoát');
    await tester.pumpAndSettle();

    expect(screenAwake.kept, isFalse);
  });

  testWidgets('lets the screen turn off while the round is paused', (
    tester,
  ) async {
    final screenAwake = FakeScreenAwake();
    await pumpScreen(
      tester,
      GameScreen(params: PhysicsParams(), screenAwake: screenAwake),
    );

    await openPause(tester);
    expect(screenAwake.kept, isFalse);

    await choose(tester, 'Tiếp tục');
    expect(screenAwake.kept, isTrue);
  });

  testWidgets('the rings stand still while the app is in the background and '
      'do not jump when it comes back', (tester) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    await pass(tester, [AppLifecycleState.resumed]);
    final params = PhysicsParams()..ringCount = 1;
    final game = await pumpScreen(tester, GameScreen(params: params));
    final ring = game.rings.single;
    ring.moveTo(Vector2(params.jetXs[0], params.lyingRingY));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('pumpLeft'))),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(frame);
    }
    await gesture.up();
    final before = ring.body.position.clone();
    expect(params.lyingRingY - before.y, greaterThan(0.1));

    await pass(tester, toBackground);
    await tester.pump(const Duration(seconds: 10));
    expect(ring.body.position, before);

    await pass(tester, toForeground);
    await tester.pump(frame);
    expect((ring.body.position - before).length, lessThan(0.5));
  });

  testWidgets('a played round that goes to the background is under Tạm dừng '
      'when the app comes back, with the clock where it was', (tester) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    await pass(tester, [AppLifecycleState.resumed]);
    await pumpScreen(tester, GameScreen(params: PhysicsParams()));
    await tester.tap(find.byKey(const Key('pumpLeft')));
    await playFor(tester, 60);
    final before = clock(tester);

    await pass(tester, toBackground);
    await tester.pump(const Duration(seconds: 10));
    await pass(tester, toForeground);
    await tester.pump(AppMotion.base);
    await playFor(tester, 60);

    expect(find.text('Tiếp tục'), findsOneWidget);
    expect(clock(tester), before);
  });

  testWidgets('a played round is paused as soon as the app loses the focus, '
      'as under the notification shade', (tester) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    await pass(tester, [AppLifecycleState.resumed]);
    await pumpScreen(tester, GameScreen(params: PhysicsParams()));
    await tester.tap(find.byKey(const Key('pumpLeft')));
    await playFor(tester, 10);

    await pass(tester, [AppLifecycleState.inactive]);
    await tester.pump(AppMotion.base);
    await pass(tester, [AppLifecycleState.resumed]);

    expect(find.text('Tiếp tục'), findsOneWidget);
  });

  testWidgets('a round that is ready stays ready while the app loses focus', (
    tester,
  ) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    await pass(tester, [AppLifecycleState.resumed]);
    await pumpScreen(tester, GameScreen(params: PhysicsParams()));

    await pass(tester, [AppLifecycleState.inactive]);
    await tester.pump(AppMotion.base);
    await pass(tester, [AppLifecycleState.resumed]);

    expect(find.text('Tiếp tục'), findsNothing);
    expect(hintOpacity(tester, 'Bấm để bơm'), greaterThan(0));
  });

  group('the accelerometer', () {
    late StreamController<Xy> accelerometer;
    setUp(() => accelerometer = StreamController.broadcast());
    tearDown(() => accelerometer.close());

    // The tilt sets the gravity only once the round is played.
    Future<void> startRound(WidgetTester tester) =>
        tester.tap(find.byKey(const Key('pumpLeft')));

    testWidgets('tilts the gravity in the tank once the round is played', (
      tester,
    ) async {
      final game = await pumpScreen(
        tester,
        GameScreen(
          params: PhysicsParams(),
          accelerometer: accelerometer.stream,
        ),
      );
      accelerometer.add((x: 9.80665, y: 0));
      await tester.pump(frame);
      expect(game.world.gravity, Vector2(0, game.params.gravity));

      await startRound(tester);
      await tester.pump(frame);
      await tester.pump(frame);

      expect(game.world.gravity.x, closeTo(-8, 0.01));
      expect(game.world.gravity.y, closeTo(0, 0.01));
    });

    testWidgets('is let go while the app is in the background and the round '
        'is paused, and listened to again at Tiếp tục', (tester) async {
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      await pass(tester, [AppLifecycleState.resumed]);
      final params = PhysicsParams();
      final game = await pumpScreen(
        tester,
        GameScreen(params: params, accelerometer: accelerometer.stream),
      );
      await startRound(tester);
      accelerometer.add((x: 9.80665, y: 0));
      await tester.pump(frame);
      await tester.pump(frame);
      expect(accelerometer.hasListener, isTrue);
      expect(game.world.gravity.x, lessThan(0));

      await pass(tester, toBackground);
      expect(accelerometer.hasListener, isFalse);

      await pass(tester, toForeground);
      await tester.pump(AppMotion.base);
      expect(accelerometer.hasListener, isFalse);

      await choose(tester, 'Tiếp tục');
      expect(accelerometer.hasListener, isTrue);
      // The reading from before the pause is forgotten.
      await tester.pump(frame);
      expect(game.world.gravity, Vector2(0, params.gravity));
    });

    testWidgets('is let go while the pause button holds the round', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        GameScreen(
          params: PhysicsParams(),
          accelerometer: accelerometer.stream,
        ),
      );
      await startRound(tester);
      await tester.pump(frame);

      await openPause(tester);
      expect(accelerometer.hasListener, isFalse);

      await choose(tester, 'Tiếp tục');
      expect(accelerometer.hasListener, isTrue);
    });

    testWidgets('is let go when the screen closes', (tester) async {
      await pumpScreen(
        tester,
        GameScreen(
          params: PhysicsParams(),
          accelerometer: accelerometer.stream,
        ),
      );
      expect(accelerometer.hasListener, isTrue);

      await tester.pumpWidget(const SizedBox());

      expect(accelerometer.hasListener, isFalse);
    });

    testWidgets('is listened to only while the tilt switch of the tuning '
        'panel is on', (tester) async {
      final params = PhysicsParams()..tiltEnabled = false;
      final game = await pumpScreen(
        tester,
        GameScreen(
          params: params,
          accelerometer: accelerometer.stream,
          tankOverlayBuilder: (onParamsChanged) =>
              TuningPanel(params: params, onChanged: onParamsChanged),
        ),
      );
      expect(accelerometer.hasListener, isFalse);
      await tester.tap(find.text('Chỉnh'));
      await tester.pump();
      final tiltSwitch = find.widgetWithText(SwitchListTile, 'tiltEnabled');
      await tester.ensureVisible(tiltSwitch);
      await tester.pump();

      await tester.tap(tiltSwitch);
      await tester.pump();
      expect(accelerometer.hasListener, isTrue);

      await startRound(tester);
      accelerometer.add((x: 9.80665, y: 0));
      await tester.pump(frame);
      expect(game.world.gravity.x, lessThan(0));
      await tester.tap(tiltSwitch);
      await tester.pump(frame);
      expect(accelerometer.hasListener, isFalse);
      expect(game.world.gravity, Vector2(0, params.gravity));
    });

    testWidgets('of a phone that has none leaves the gravity pointing to the '
        'tank floor', (tester) async {
      final params = PhysicsParams();
      final game = await pumpScreen(
        tester,
        GameScreen(params: params, accelerometer: accelerometer.stream),
      );

      accelerometer.addError(Exception('NO_SENSOR'));
      await tester.pump(frame);

      expect(tester.takeException(), isNull);
      expect(accelerometer.hasListener, isFalse);
      expect(game.world.gravity, Vector2(0, params.gravity));

      await pass(tester, [AppLifecycleState.resumed]);
      await pass(tester, toBackground);
      await pass(tester, toForeground);
      expect(accelerometer.hasListener, isFalse);
    });
  });
}
