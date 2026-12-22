import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/app.dart';
import 'package:ring_toy/l10n/app_localizations.dart';
import 'package:ring_toy/ui/components/app_page.dart';
import 'package:ring_toy/ui/home_screen.dart';
import 'package:ring_toy/ui/tokens.dart';

import 'drawn.dart';

void main() {
  // The test font is much wider than Nunito.
  setUpAll(
    () => (FontLoader(
      AppText.family,
    )..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load(),
  );

  Future<void> pumpHome(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      localizationsDelegates: localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HomeScreen(
        gameBuilder: (_) => const SizedBox(),
        settingsBuilder: (_) => const SizedBox(),
      ),
    ),
  );

  for (final size in screens) {
    testWidgets('what lies on the background stands out from it at '
        '${size.width.toInt()} × ${size.height.toInt()}', (tester) async {
      useScreen(tester, size);
      await pumpHome(tester);
      final onBackground = [
        tester.getRect(find.text('Ring Toy')),
        tester.getRect(find.byIcon(Icons.settings_rounded)),
      ];

      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: const MaterialApp(
            home: AppPage(
              background: HomeScreen.background,
              child: SizedBox.expand(),
            ),
          ),
        ),
      );
      final page = await drawn(tester, key, HomeScreen.background);

      // The picture, not the flat color under it: deeper at the bottom.
      expect(
        page.at(2, size.height.toInt() - 2).computeLuminance(),
        lessThan(AppColors.waterTop.computeLuminance() - 0.05),
      );
      for (final area in onBackground) {
        expect(
          page.contrast(AppColors.textPrimary, area),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  }

  testWidgets('each card has a picture of its own', (tester) async {
    await pumpHome(tester);
    final pictures = {
      for (final card in tester.widgetList<ModeCard>(find.byType(ModeCard)))
        card.picture,
    };
    expect(pictures, hasLength(3));

    await tester.runAsync(() async {
      for (final picture in pictures) {
        await precacheImage(
          picture,
          tester.element(find.byType(HomeScreen)),
          onError: (error, _) => fail('$picture: $error'),
        );
      }
    });
  });
}
