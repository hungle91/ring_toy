import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/services/settings.dart';
import 'package:ring_toy/services/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

void main() {
  const classic = RecordedMode.classic;
  const color = RecordedMode.color;

  group('best time', () {
    setUp(useStored);

    test('is absent before any round', () async {
      final storage = await Storage.load();
      expect(storage.bestTime(classic), isNull);
      expect(storage.bestTime(color), isNull);
    });

    test('is overwritten only by a shorter time', () async {
      final storage = await Storage.load();
      expect(storage.submitTime(classic, const Duration(seconds: 60)), isTrue);
      expect(storage.submitTime(classic, const Duration(seconds: 70)), isFalse);
      expect(storage.submitTime(classic, const Duration(seconds: 60)), isFalse);
      expect(storage.bestTime(classic), const Duration(seconds: 60));
      expect(storage.submitTime(classic, const Duration(seconds: 50)), isTrue);
      expect(storage.bestTime(classic), const Duration(seconds: 50));
    });

    test('is kept after the app is opened again', () async {
      (await Storage.load()).submitTime(
        classic,
        const Duration(milliseconds: 58700),
      );
      final reopened = await Storage.load();
      expect(reopened.bestTime(classic), const Duration(milliseconds: 58700));
    });

    test('is kept apart for Classic and Color', () async {
      final storage = await Storage.load();
      storage.submitTime(classic, const Duration(seconds: 60));
      expect(storage.bestTime(color), isNull);
      storage.submitTime(color, const Duration(seconds: 90));
      expect(storage.bestTime(classic), const Duration(seconds: 60));
      expect(storage.bestTime(color), const Duration(seconds: 90));
    });

    test('is stored in milliseconds under the documented keys', () async {
      final storage = await Storage.load();
      storage.submitTime(classic, const Duration(milliseconds: 1500));
      storage.submitTime(color, const Duration(milliseconds: 2500));
      final prefs = SharedPreferencesAsync();
      expect(await prefs.getInt('best_time_classic_ms'), 1500);
      expect(await prefs.getInt('best_time_color_ms'), 2500);
    });
  });

  group('the full version', () {
    setUp(useStored);

    test('is not owned before it is bought', () async {
      expect((await Storage.load()).fullVersion, isFalse);
    });

    test('is kept after the app is opened again, under the documented '
        'key', () async {
      await (await Storage.load()).setFullVersion(true);
      expect((await Storage.load()).fullVersion, isTrue);
      expect(
        await SharedPreferencesAsync().getBool('entitlement_full'),
        isTrue,
      );
    });
  });

  group('corrupt or missing data', () {
    test('reads as the defaults', () async {
      useStored({
        'best_time_classic_ms': 'abc',
        'best_time_color_ms': -5,
        'settings_sound': 'yes',
        'settings_locale': 'fr',
      });
      final storage = await Storage.load();
      expect(storage.bestTime(classic), isNull);
      expect(storage.bestTime(color), isNull);
      expect(storage.flag(Setting.sound), isTrue);
      expect(storage.languageCode, isNull);
    });

    test('is replaced by the next valid time', () async {
      useStored({'best_time_classic_ms': 'abc'});
      final storage = await Storage.load();
      expect(storage.submitTime(classic, const Duration(seconds: 5)), isTrue);
      expect(storage.bestTime(classic), const Duration(seconds: 5));
    });
  });

  group('Settings', () {
    setUp(useStored);

    test(
      'sound, haptics and tilt are on and the language follows the phone',
      () async {
        final settings = Settings(await Storage.load());
        expect(settings.sound, isTrue);
        expect(settings.haptics, isTrue);
        expect(settings.tilt, isTrue);
        expect(settings.locale, isNull);
      },
    );

    test('are kept after the app is opened again', () async {
      final settings = Settings(await Storage.load());
      settings.sound = false;
      settings.tilt = false;
      settings.locale = const Locale('vi');
      final reopened = Settings(await Storage.load());
      expect(reopened.sound, isFalse);
      expect(reopened.haptics, isTrue);
      expect(reopened.tilt, isFalse);
      expect(reopened.locale, const Locale('vi'));
    });

    test('follow the phone again after the language is cleared', () async {
      final settings = Settings(await Storage.load());
      settings.locale = const Locale('en');
      settings.locale = null;
      expect(Settings(await Storage.load()).locale, isNull);
    });

    test('notify only when a value changes', () async {
      final settings = Settings(await Storage.load());
      var calls = 0;
      settings.addListener(() => calls++);
      settings.haptics = true;
      settings.locale = null;
      expect(calls, 0);
      settings.haptics = false;
      settings.locale = const Locale('en');
      expect(calls, 2);
    });
  });
}
