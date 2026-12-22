import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/app.dart';
import 'package:ring_toy/l10n/app_localizations.dart';
import 'package:ring_toy/game/tilt.dart';
import 'package:ring_toy/services/settings.dart';
import 'package:ring_toy/services/storage.dart';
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

  Future<Settings> pumpSettings(WidgetTester tester) async {
    final settings = Settings(await Storage.load());
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(
          settings: settings,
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

  group('the layout', () {
    void useScreen(WidgetTester tester, Size size) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('fits a small phone with the largest text', (tester) async {
      useScreen(tester, const Size(360, 640));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpSettings(tester);

      expect(tester.takeException(), isNull);
      expect(
        tester.getBottomLeft(find.text('Phiên bản 1.2.3')).dy,
        lessThan(640),
      );
      // One line at 1.3 times the size of the token.
      expect(
        tester.getSize(find.text('Âm thanh')).height,
        closeTo(22 * 1.3, 1),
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
