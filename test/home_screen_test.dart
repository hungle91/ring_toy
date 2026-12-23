import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/ui/components/app_icon_button.dart';
import 'package:ring_toy/app.dart';
import 'package:ring_toy/l10n/app_localizations.dart';
import 'package:ring_toy/game/modes/classic_mode.dart';
import 'package:ring_toy/game/modes/color_mode.dart';
import 'package:ring_toy/game/modes/game_mode.dart';
import 'package:ring_toy/game/modes/relax_mode.dart';
import 'package:ring_toy/services/ads.dart';
import 'package:ring_toy/services/purchases.dart';
import 'package:ring_toy/services/storage.dart';
import 'package:ring_toy/ui/components/ad_slot.dart';
import 'package:ring_toy/ui/components/app_dialog.dart';
import 'package:ring_toy/ui/home_screen.dart';
import 'package:ring_toy/ui/tokens.dart';

import 'fakes.dart';

void main() {
  // The test font is much wider than Nunito.
  setUpAll(
    () => (FontLoader(
      AppText.family,
    )..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load(),
  );
  setUp(useStored);

  /// Opens the home screen, with a bare page in the place of the play screen.
  /// Returns the modes it was opened with.
  Future<List<GameMode>> pumpHome(
    WidgetTester tester, {
    Storage? storage,
    Purchases? purchases,
    Ads? ads,
  }) async {
    final opened = <GameMode>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomeScreen(
          storage: storage,
          purchases: purchases,
          ads: ads,
          gameBuilder: (mode) {
            if (!opened.contains(mode)) opened.add(mode);
            return const Text('play screen');
          },
          settingsBuilder: (_) => const Text('settings screen'),
        ),
      ),
    );
    return opened;
  }

  void useScreen(WidgetTester tester, Size size, {FakeViewPadding? padding}) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    if (padding != null) {
      tester.view
        ..padding = padding
        ..viewPadding = padding;
    }
    addTearDown(tester.view.reset);
  }

  Finder card(String mode) =>
      find.ancestor(of: find.text(mode), matching: find.byType(ModeCard));

  testWidgets('each card opens its own mode', (tester) async {
    final opened = await pumpHome(tester);

    for (final mode in ['Cổ điển', 'Thư giãn', 'Xếp màu']) {
      await tester.tap(find.text(mode));
      await tester.pumpAndSettle();
      expect(find.text('play screen'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('play screen'), findsNothing);
    }

    expect(opened, [
      allOf(isA<ClassicMode>(), isNot(isA<ColorMode>())),
      isA<RelaxMode>(),
      isA<ColorMode>(),
    ]);
  });

  testWidgets('the cards show the best time of their mode, or that there is '
      'none', (tester) async {
    useStored({'best_time_classic_ms': 83456});
    await pumpHome(tester, storage: await Storage.load());

    Finder on(String mode, String text) =>
        find.descendant(of: card(mode), matching: find.text(text));
    expect(on('Cổ điển', 'Kỷ lục 1:23,4'), findsOneWidget);
    expect(on('Thư giãn', 'Chơi không giờ'), findsOneWidget);
    expect(on('Xếp màu', 'Chưa có kỷ lục'), findsOneWidget);
  });

  testWidgets('a best time set in the round is on the card when the player '
      'comes back', (tester) async {
    final storage = await Storage.load();
    await pumpHome(tester, storage: storage);

    await tester.tap(find.text('Xếp màu'));
    await tester.pumpAndSettle();
    storage.submitTime(RecordedMode.color, const Duration(seconds: 42));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Kỷ lục 0:42,0'), findsOneWidget);
    expect(find.text('Chưa có kỷ lục'), findsOneWidget);
  });

  group('the full version', () {
    Future<FakeStore> pumpLocked(WidgetTester tester) async {
      useStored({'best_time_color_ms': 42000});
      final store = FakeStore();
      final storage = await Storage.load();
      await pumpHome(
        tester,
        storage: storage,
        purchases: Purchases(store, storage),
      );
      await tester.pump();
      return store;
    }

    // The first Opacity of a card is that of its Pressable.
    double pictureOpacity(WidgetTester tester, String mode) => tester
        .widget<Opacity>(
          find.descendant(of: card(mode), matching: find.byType(Opacity)).last,
        )
        .opacity;

    testWidgets('locks the Color card until it is bought', (tester) async {
      await pumpLocked(tester);

      expect(
        find.descendant(
          of: card('Xếp màu'),
          matching: find.byIcon(Icons.lock_rounded),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card('Xếp màu'), matching: find.text('Bản đầy đủ')),
        findsOneWidget,
      );
      expect(pictureOpacity(tester, 'Xếp màu'), AppOpacity.lockedPicture);
      expect(pictureOpacity(tester, 'Cổ điển'), 1);
      expect(find.byIcon(Icons.lock_rounded), findsOneWidget);

      await tester.tap(find.text('Xếp màu'));
      await tester.pumpAndSettle();
      expect(find.text('play screen'), findsNothing);
      expect(find.byType(AppDialog), findsOneWidget);
    });

    testWidgets('Mở bản đầy đủ opens the full version dialog', (tester) async {
      await pumpLocked(tester);

      await tester.tap(find.text('Mở bản đầy đủ'));
      await tester.pumpAndSettle();

      expect(find.text('Mua · 69.000 ₫'), findsOneWidget);
    });

    testWidgets('once bought, the lock and Mở bản đầy đủ go at once and the '
        'Color card opens its mode', (tester) async {
      final store = await pumpLocked(tester);
      await tester.tap(find.text('Mở bản đầy đủ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mua · 69.000 ₫'));
      await tester.pump();

      store.send(PurchaseStatus.purchased);
      await tester.pumpAndSettle();

      expect(find.byType(AppDialog), findsNothing);
      expect(find.byIcon(Icons.lock_rounded), findsNothing);
      expect(find.text('Mở bản đầy đủ'), findsNothing);
      expect(find.text('Kỷ lục 0:42,0'), findsOneWidget);
      await tester.tap(find.text('Xếp màu'));
      await tester.pumpAndSettle();
      expect(find.text('play screen'), findsOneWidget);
    });
  });

  testWidgets('the back button of Android leaves the app', (tester) async {
    final calls = recordPlatformCalls(tester);
    await pumpHome(tester);

    await tester.binding.handlePopRoute();

    expect(calls, contains('SystemNavigator.pop'));
  });

  testWidgets('the settings button opens the settings screen', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();

    expect(find.text('settings screen'), findsOneWidget);
  });

  testWidgets('fades to the play screen', (tester) async {
    double opacity() => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.text('play screen'),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;
    await pumpHome(tester);
    await tester.tap(find.text('Cổ điển'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(opacity(), lessThan(1));
    await tester.pump(AppMotion.base);
    expect(opacity(), 1);
  });

  group('the banner', () {
    Future<(FakeAdsSdk, Ads)> startAds() async {
      final sdk = FakeAdsSdk();
      final ads = Ads(sdk, fullVersion: false);
      await ads.start();
      return (sdk, ads);
    }

    testWidgets('keeps its place while it loads, once it is there and when '
        'there is no ad', (tester) async {
      useScreen(tester, const Size(360, 640));
      final (sdk, ads) = await startAds();
      await pumpHome(tester, ads: ads);
      final slot = tester.getRect(find.byType(AdSlot));
      final classic = tester.getRect(card('Cổ điển'));
      expect(slot.bottom, 640);

      sdk.banners.single.succeed();
      await tester.pumpAndSettle();
      final ad = tester.getRect(find.byWidget(sdk.banners.single.view));
      expect(ad.size, const Size(320, 50));
      expect(ad.bottom, 640);
      expect(tester.getRect(card('Cổ điển')), classic);

      final (offline, offlineAds) = await startAds();
      await tester.pumpWidget(const SizedBox());
      await pumpHome(tester, ads: offlineAds);
      offline.banners.single.fail();
      await tester.pumpAndSettle();
      expect(tester.getRect(card('Cổ điển')), classic);
      expect(
        find.descendant(
          of: find.byType(AdSlot),
          matching: find.byType(ColoredBox),
        ),
        findsNothing,
      );
    });

    testWidgets('is at least 24 away from what can be tapped', (tester) async {
      // Too low for the cards, so that they reach the banner.
      useScreen(tester, const Size(360, 400));
      final (sdk, ads) = await startAds();
      await pumpHome(tester, ads: ads);
      sdk.banners.single.succeed();
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.byWidget(sdk.banners.single.view)).top -
            tester.getRect(find.byType(SingleChildScrollView)).bottom,
        greaterThanOrEqualTo(24),
      );
    });

    testWidgets('that failed is asked for again when the player comes back', (
      tester,
    ) async {
      final (sdk, ads) = await startAds();
      await pumpHome(tester, ads: ads);
      sdk.banners.single.fail();
      await tester.pumpAndSettle();
      expect(sdk.banners, hasLength(1));

      await tester.tap(find.text('Thư giãn'));
      await tester.pumpAndSettle();
      expect(sdk.banners, hasLength(1));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(sdk.banners, hasLength(2));

      sdk.banners.last.fail();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppIconButton));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(sdk.banners, hasLength(3));
    });

    testWidgets('goes, with its place, as soon as the player owns the full '
        'version', (tester) async {
      final store = FakeStore();
      final purchases = Purchases(store, await Storage.load());
      addTearDown(purchases.dispose);
      final (sdk, ads) = await startAds();
      await pumpHome(tester, purchases: purchases, ads: ads);
      sdk.banners.single.succeed();
      await tester.pumpAndSettle();
      expect(find.byWidget(sdk.banners.single.view), findsOneWidget);

      store.owned = true;
      await purchases.restore();
      await tester.pumpAndSettle();

      expect(find.byWidget(sdk.banners.single.view), findsNothing);
      expect(tester.getSize(find.byType(AdSlot)).height, 0);

      await tester.tap(find.text('Thư giãn'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(sdk.banners, hasLength(1));
    });
  });

  group('the layout', () {
    testWidgets('keeps clear of the notch and the navigation bar', (
      tester,
    ) async {
      // Too low for the cards, so that they reach the bottom.
      useScreen(
        tester,
        const Size(360, 400),
        padding: const FakeViewPadding(top: 40, bottom: 48),
      );
      await pumpHome(tester);

      expect(
        tester.getTopLeft(find.byType(AppIconButton)).dy,
        greaterThanOrEqualTo(40),
      );
      await tester.scrollUntilVisible(find.text('Xếp màu'), 50);
      await tester.drag(find.text('Xếp màu'), const Offset(0, -500));
      await tester.pump();
      expect(
        tester.getBottomLeft(card('Xếp màu')).dy,
        lessThanOrEqualTo(400 - 48),
      );
    });

    testWidgets('is 480 wide at most, in the middle of a tablet', (
      tester,
    ) async {
      useScreen(tester, const Size(800, 1280));
      await pumpHome(tester);

      final rect = tester.getRect(card('Cổ điển'));
      expect(rect.width, 480 - 2 * AppSpace.s4);
      expect(rect.center.dx, 400);
      expect(tester.getTopRight(find.byType(AppIconButton)).dx, rect.right);
    });

    testWidgets('leaves room for the button of the full version and a banner '
        'on a small phone', (tester) async {
      useScreen(
        tester,
        const Size(360, 640),
        padding: const FakeViewPadding(top: 24, bottom: 48),
      );
      await pumpHome(tester);

      final content = tester.getSize(find.byType(SingleChildScrollView));
      const buttonAndBanner = AppSpace.s6 + 56 + AppSpace.s6 + 50;
      expect(
        AppTouch.min + content.height + buttonAndBanner,
        lessThanOrEqualTo(640 - 24 - 48),
      );
    });
  });
}
