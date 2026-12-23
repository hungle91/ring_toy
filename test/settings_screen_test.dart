import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/app.dart';
import 'package:ring_toy/l10n/app_localizations.dart';
import 'package:ring_toy/game/tilt.dart';
import 'package:ring_toy/services/ads.dart';
import 'package:ring_toy/services/purchases.dart';
import 'package:ring_toy/services/settings.dart';
import 'package:ring_toy/services/storage.dart';
import 'package:ring_toy/ui/components/app_dialog.dart';
import 'package:ring_toy/ui/components/app_switch_row.dart';
import 'package:ring_toy/ui/settings_screen.dart';
import 'package:ring_toy/ui/tokens.dart';

import 'fakes.dart';

void main() {
  // The test font is much wider than Nunito.
  setUpAll(
    () => (FontLoader(
      AppText.family,
    )..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load(),
  );

  late StreamController<Xy> accelerometer;
  setUp(() {
    useStored();
    accelerometer = StreamController.broadcast();
  });
  tearDown(() => accelerometer.close());

  Future<Settings> pumpSettings(
    WidgetTester tester, {
    Purchases? purchases,
    Ads? ads,
    OpenUrl? openUrl,
    Locale locale = const Locale('vi'),
  }) async {
    final settings = Settings(await Storage.load());
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(
          settings: settings,
          purchases: purchases,
          ads: ads,
          openUrl: openUrl,
          accelerometer: accelerometer.stream,
          version: '1.2.3',
        ),
      ),
    );
    return settings;
  }

  AppSwitchRow row(WidgetTester tester, String label) =>
      tester.widget(find.widgetWithText(AppSwitchRow, label));

  testWidgets('each switch turns its own setting off at once, and it stays '
      'off when the app opens again', (tester) async {
    final settings = await pumpSettings(tester);
    expect(
      (settings.sound, settings.haptics, settings.tilt),
      (true, true, true),
    );

    await tester.tap(find.text('Âm thanh'));
    await tester.pump();
    expect(settings.sound, isFalse);
    expect(row(tester, 'Âm thanh').value, isFalse);
    expect(settings.haptics, isTrue);

    await tester.tap(find.text('Rung'));
    await tester.pump();
    expect(settings.haptics, isFalse);
    expect(settings.tilt, isTrue);

    await tester.tap(find.text('Nghiêng máy'));
    await tester.pump();
    expect(settings.tilt, isFalse);

    final reopened = Settings(await Storage.load());
    expect(
      (reopened.sound, reopened.haptics, reopened.tilt),
      (false, false, false),
    );
  });

  testWidgets('shows the note of the tilt and the version', (tester) async {
    await pumpSettings(tester);

    expect(
      find.text('Tắt nếu bạn chơi khi nằm hoặc dùng tablet.'),
      findsOneWidget,
    );
    expect(find.text('Phiên bản 1.2.3'), findsOneWidget);
  });

  testWidgets('on a phone without an accelerometer the tilt is off and '
      'disabled, and what the player chose is kept', (tester) async {
    final settings = await pumpSettings(tester);

    accelerometer.addError(PlatformException(code: 'NO_SENSOR'));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(row(tester, 'Nghiêng máy').value, isFalse);
    expect(row(tester, 'Nghiêng máy').onChanged, isNull);
    expect(row(tester, 'Rung').onChanged, isNotNull);
    expect(settings.tilt, isTrue);
    expect(accelerometer.hasListener, isFalse);
  });

  testWidgets('lets the accelerometer go after its first reading', (
    tester,
  ) async {
    await pumpSettings(tester);
    expect(accelerometer.hasListener, isTrue);

    accelerometer.add((x: 0, y: 9.8));
    await tester.pump();

    expect(accelerometer.hasListener, isFalse);
    expect(row(tester, 'Nghiêng máy').onChanged, isNotNull);
  });

  testWidgets('lets the accelerometer go when it closes before a reading', (
    tester,
  ) async {
    await pumpSettings(tester);

    await tester.pumpWidget(const SizedBox());

    expect(accelerometer.hasListener, isFalse);
  });

  group('the full version', () {
    Future<FakeStore> pumpWithStore(WidgetTester tester) async {
      final store = FakeStore();
      await pumpSettings(
        tester,
        purchases: Purchases(store, await Storage.load()),
      );
      await tester.pump();
      return store;
    }

    testWidgets('Mở bản đầy đủ opens the full version dialog', (tester) async {
      await pumpWithStore(tester);

      await tester.tap(find.text('Mở bản đầy đủ'));
      await tester.pumpAndSettle();

      expect(find.text('Mua · 69.000 ₫'), findsOneWidget);
      expect(find.text('Không tìm thấy giao dịch nào.'), findsNothing);
    });

    testWidgets('Khôi phục giao dịch opens the dialog and restores at once', (
      tester,
    ) async {
      await pumpWithStore(tester);

      await tester.tap(find.text('Khôi phục giao dịch'));
      await tester.pumpAndSettle();

      expect(find.byType(AppDialog), findsOneWidget);
      expect(find.text('Không tìm thấy giao dịch nào.'), findsOneWidget);
    });

    testWidgets('once the full version is restored, Mở bản đầy đủ goes and '
        'Khôi phục giao dịch stays', (tester) async {
      final store = await pumpWithStore(tester);
      store.owned = true;

      await tester.tap(find.text('Khôi phục giao dịch'));
      await tester.pumpAndSettle();

      expect(find.byType(AppDialog), findsNothing);
      expect(find.text('Mở bản đầy đủ'), findsNothing);
      expect(find.text('Khôi phục giao dịch'), findsOneWidget);
    });
  });

  group('privacy', () {
    Future<FakeAdsSdk> pumpWithAds(
      WidgetTester tester, {
      required bool privacyOptions,
    }) async {
      final sdk = FakeAdsSdk()..privacyOptions = privacyOptions;
      final ads = Ads(sdk, fullVersion: false);
      await ads.start();
      await pumpSettings(tester, ads: ads);
      return sdk;
    }

    testWidgets('Tùy chọn quyền riêng tư opens the form of the ads SDK again', (
      tester,
    ) async {
      final sdk = await pumpWithAds(tester, privacyOptions: true);

      await tester.tap(find.text('Tùy chọn quyền riêng tư'));

      expect(sdk.calls.last, 'showPrivacyOptionsForm');
    });

    testWidgets('has no Tùy chọn quyền riêng tư where the ads SDK does not ask '
        'for it', (tester) async {
      await pumpWithAds(tester, privacyOptions: false);

      expect(find.text('Tùy chọn quyền riêng tư'), findsNothing);
      expect(find.text('Chính sách riêng tư'), findsOneWidget);
    });

    testWidgets('has no Tùy chọn quyền riêng tư once the player owns the full '
        'version', (tester) async {
      final ads = Ads(FakeAdsSdk()..privacyOptions = true, fullVersion: false);
      await ads.start();
      await pumpSettings(
        tester,
        ads: ads,
        purchases: Purchases(FakeStore()..owned = true, await Storage.load()),
      );
      await tester.pump();

      expect(find.text('Tùy chọn quyền riêng tư'), findsNothing);
      expect(find.text('Chính sách riêng tư'), findsOneWidget);
    });

    testWidgets('has no Tùy chọn quyền riêng tư without the ads', (
      tester,
    ) async {
      await pumpSettings(tester);

      expect(find.text('Tùy chọn quyền riêng tư'), findsNothing);
    });

    testWidgets('Chính sách riêng tư and Điều khoản sử dụng open their pages '
        'in Vietnamese', (tester) async {
      final opened = <Uri>[];
      await pumpSettings(tester, openUrl: (url) async => opened.add(url));

      await tester.tap(find.text('Chính sách riêng tư'));
      await tester.tap(find.text('Điều khoản sử dụng'));

      expect(opened, [
        Uri.parse('https://ringtoy.xocami.com/privacy/?language=vi'),
        Uri.parse('https://ringtoy.xocami.com/terms/?language=vi'),
      ]);
    });

    testWidgets('the pages open in English when the app is in English', (
      tester,
    ) async {
      final opened = <Uri>[];
      await pumpSettings(
        tester,
        openUrl: (url) async => opened.add(url),
        locale: const Locale('en'),
      );

      await tester.tap(find.text('Privacy policy'));
      await tester.tap(find.text('Terms of use'));

      expect(opened, [
        Uri.parse('https://ringtoy.xocami.com/privacy/?language=en'),
        Uri.parse('https://ringtoy.xocami.com/terms/?language=en'),
      ]);
    });

    testWidgets('a page that cannot be opened changes nothing', (tester) async {
      await pumpSettings(
        tester,
        openUrl: (url) async => throw StateError('no browser'),
      );

      await tester.tap(find.text('Chính sách riêng tư'));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('the layout', () {
    void useScreen(WidgetTester tester, Size size) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('fits a small phone', (tester) async {
      useScreen(tester, const Size(360, 640));
      await pumpSettings(tester);

      expect(tester.takeException(), isNull);
      expect(
        tester.getBottomLeft(find.text('Phiên bản 1.2.3')).dy,
        lessThan(640),
      );
    });

    testWidgets('is 480 wide at most, in the middle of a tablet', (
      tester,
    ) async {
      useScreen(tester, const Size(800, 1280));
      await pumpSettings(tester);

      final rect = tester.getRect(find.widgetWithText(AppSwitchRow, 'Rung'));
      expect(rect.width, 480 - 2 * AppSpace.s4);
      expect(rect.center.dx, 400);
    });
  });
}
