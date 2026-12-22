import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/app.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/l10n/app_localizations.dart';
import 'package:ring_toy/services/settings.dart';
import 'package:ring_toy/services/storage.dart';
import 'package:ring_toy/ui/components/app_dialog.dart';
import 'package:ring_toy/ui/result_dialog.dart';
import 'package:ring_toy/ui/tokens.dart';

import 'fakes.dart';

Future<void> openApp(WidgetTester tester) async {
  await tester.pumpWidget(
    RingToyApp(
      params: PhysicsParams(),
      settings: Settings(await Storage.load()),
      version: '1.2.3',
    ),
  );
}

void phoneSpeaks(WidgetTester tester, List<Locale> locales) {
  tester.platformDispatcher.localesTestValue = locales;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

Set<String> keysOf(String arb) =>
    (jsonDecode(File(arb).readAsStringSync()) as Map<String, dynamic>).keys
        .where((key) => !key.startsWith('@'))
        .toSet();

void main() {
  // The test font is much wider than Nunito.
  setUpAll(
    () => (FontLoader(
      AppText.family,
    )..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load(),
  );
  setUp(useStored);

  test('both languages have the same strings', () {
    expect(keysOf('lib/l10n/app_vi.arb'), keysOf('lib/l10n/app_en.arb'));
  });

  for (final (phone, classic) in [
    (const [Locale('vi', 'VN')], 'Cổ điển'),
    (const [Locale('en', 'GB')], 'Classic'),
    (const [Locale('fr', 'FR')], 'Classic'),
  ]) {
    testWidgets('follows the phone in ${phone.first}', (tester) async {
      phoneSpeaks(tester, phone);
      await openApp(tester);

      expect(find.text(classic), findsOneWidget);
    });
  }

  testWidgets('keeps the language the player chose over that of the phone', (
    tester,
  ) async {
    useStored({'settings_locale': 'vi'});
    phoneSpeaks(tester, const [Locale('en', 'US')]);
    await openApp(tester);

    expect(find.text('Cổ điển'), findsOneWidget);
  });

  Future<void> openLanguageList(
    WidgetTester tester, {
    required String language,
  }) async {
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text(language));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String option) async {
    await tester.tap(
      find.descendant(of: find.byType(AppDialog), matching: find.text(option)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a language chosen in the settings shows at once, and stays '
      'when the app opens again', (tester) async {
    phoneSpeaks(tester, const [Locale('en', 'US')]);
    await openApp(tester);
    await openLanguageList(tester, language: 'Language');

    await choose(tester, 'Tiếng Việt');

    expect(find.byType(AppDialog), findsNothing);
    expect(find.text('Cài đặt'), findsOneWidget);
    expect(find.text('Âm thanh'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await openApp(tester);
    expect(find.text('Cổ điển'), findsOneWidget);
  });

  testWidgets('Theo máy follows the phone again', (tester) async {
    useStored({'settings_locale': 'vi'});
    phoneSpeaks(tester, const [Locale('en', 'US')]);
    await openApp(tester);
    await openLanguageList(tester, language: 'Ngôn ngữ');

    await choose(tester, 'Theo máy');

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('System default'), findsOneWidget);
    expect(Settings(await Storage.load()).locale, isNull);
  });

  for (final code in ['vi', 'en']) {
    testWidgets('no page or dialog overflows in $code on a small phone', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      useStored({'settings_locale': code, 'best_time_classic_ms': 83456});
      final l10n = lookupAppLocalizations(Locale(code));
      // Not pumpAndSettle: the game of the play screen never settles.
      Future<void> wait() async {
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      }

      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await wait();
      }

      Future<void> back() async {
        await tester.binding.handlePopRoute();
        await wait();
      }

      await openApp(tester);
      await wait();
      await tap(find.byIcon(Icons.settings_rounded));
      await tap(find.text(l10n.language));
      await back();
      await back();
      for (final mode in [l10n.modeClassic, l10n.modeRelax, l10n.modeColor]) {
        await tap(find.text(mode));
        await tap(find.byIcon(Icons.pause_rounded));
        await tap(find.text(l10n.quit));
      }
      showResultDialog(
        tester.element(find.text(l10n.modeClassic)),
        time: const Duration(minutes: 65),
        best: const Duration(minutes: 65),
        isNewBest: true,
      ).ignore();
      await wait();
      expect(find.text(l10n.newBest), findsOneWidget);
    });
  }
}
