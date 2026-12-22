import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/app.dart';
import 'package:ring_toy/l10n/app_localizations.dart';
import 'package:ring_toy/game/modes/classic_mode.dart';
import 'package:ring_toy/game/modes/color_mode.dart';
import 'package:ring_toy/game/modes/game_mode.dart';
import 'package:ring_toy/game/modes/relax_mode.dart';
import 'package:ring_toy/services/storage.dart';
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
  }) async {
    final opened = <GameMode>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomeScreen(
          storage: storage,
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

  testWidgets('the back button of Android leaves the app', (tester) async {
    final calls = recordPlatformCalls(tester);
    await pumpHome(tester);

    await tester.binding.handlePopRoute();

    expect(calls, contains('SystemNavigator.pop'));
  });

  testWidgets('a card is read out as one button, with its best time as a '
      'sentence', (tester) async {
    useStored({'best_time_classic_ms': 83456});
    await pumpHome(tester, storage: await Storage.load());

    expect(
      tester.getSemantics(card('Cổ điển')),
      isSemantics(
        label: 'Cổ điển\nKỷ lục 1 phút 23 giây',
        isButton: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('the settings button opens the settings screen', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.bySemanticsLabel('Cài đặt'));
    await tester.pumpAndSettle();

    expect(find.text('settings screen'), findsOneWidget);
  });

  testWidgets('a screen reader is told that the play screen is a new page', (
    tester,
  ) async {
    await pumpHome(tester);
    await tester.tap(find.text('Cổ điển'));
    await tester.pumpAndSettle();

    expect(
      find.ancestor(
        of: find.text('play screen'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.scopesRoute == true,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('fades to the play screen, or shows it at once when motion is '
      'reduced', (tester) async {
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
    Future<void> open() async {
      await pumpHome(tester);
      await tester.tap(find.text('Cổ điển'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
    }

    await open();
    expect(opacity(), lessThan(1));
    await tester.pump(AppMotion.base);
    expect(opacity(), 1);

    await tester.pumpWidget(const SizedBox());
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open();
    expect(opacity(), 1);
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
        tester.getTopLeft(find.bySemanticsLabel('Cài đặt')).dy,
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
      expect(
        tester.getTopRight(find.bySemanticsLabel('Cài đặt')).dx,
        rect.right,
      );
    });

    testWidgets('leaves room for the button of the full version and a banner '
        'on a small phone with the largest text', (tester) async {
      useScreen(
        tester,
        const Size(360, 640),
        padding: const FakeViewPadding(top: 24, bottom: 48),
      );
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpHome(tester);

      final content = tester.getSize(find.byType(SingleChildScrollView));
      const buttonAndBanner = AppSpace.s6 + 56 + AppSpace.s6 + 50;
      expect(
        AppTouch.min + content.height + buttonAndBanner,
        lessThanOrEqualTo(640 - 24 - 48),
      );
      // One line at 1.3 times the size of the token.
      expect(
        tester.getSize(find.text('Ring Toy')).height,
        closeTo(34 * 1.3, 1),
      );
    });
  });
}
