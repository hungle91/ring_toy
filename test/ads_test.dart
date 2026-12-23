import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/services/ads.dart';

import 'fakes.dart';

void main() {
  test('asks for the consent, shows its form, and only then starts the ads '
      'SDK', () async {
    final sdk = FakeAdsSdk();
    final ads = Ads(sdk, fullVersion: false);

    await ads.start();

    expect(
      sdk.calls,
      containsAllInOrder([
        'requestConsentInfoUpdate',
        'showConsentFormIfRequired',
        'canRequestAds',
        'initialize',
      ]),
    );
    expect(sdk.calls.where((call) => call == 'initialize'), hasLength(1));
    expect(ads.canRequestAds, isTrue);
  });

  test(
    'does not start the ads SDK while the consent does not allow ads',
    () async {
      final sdk = FakeAdsSdk()..allowed = false;
      final ads = Ads(sdk, fullVersion: false);

      await ads.start();

      expect(sdk.calls, isNot(contains('initialize')));
      expect(ads.canRequestAds, isFalse);
    },
  );

  test(
    'never calls the ads SDK for a player who owns the full version',
    () async {
      final sdk = FakeAdsSdk()..privacyOptions = true;
      final ads = Ads(sdk, fullVersion: true);

      await ads.start();
      await ads.showPrivacyOptions();

      expect(sdk.calls, isEmpty);
      expect(ads.canRequestAds, isFalse);
      expect(ads.privacyOptionsRequired, isFalse);
    },
  );

  test(
    'tells whether the player has to be offered the privacy options',
    () async {
      final ads = Ads(FakeAdsSdk()..privacyOptions = true, fullVersion: false);
      expect(ads.privacyOptionsRequired, isFalse);

      await ads.start();

      expect(ads.privacyOptionsRequired, isTrue);
    },
  );

  group('when Google does not answer the consent update', () {
    test('at all, the form is left out and the consent of an earlier opening '
        'still starts the ads SDK', () async {
      final sdk = FakeAdsSdk()..down = true;
      final ads = Ads(sdk, fullVersion: false);

      await ads.start();

      expect(sdk.calls, isNot(contains('showConsentFormIfRequired')));
      expect(sdk.calls, containsAllInOrder(['canRequestAds', 'initialize']));
      expect(ads.canRequestAds, isTrue);
    });

    test('and no consent was given before, there are no ads', () async {
      final sdk = FakeAdsSdk()
        ..down = true
        ..allowed = false;

      await Ads(sdk, fullVersion: false).start();

      expect(sdk.calls, isNot(contains('initialize')));
    });

    testWidgets('within 2 seconds, the app stops waiting and never shows the '
        'form. The late answer only tells whether the privacy options are '
        'needed', (tester) async {
      final answer = Completer<void>();
      final sdk = FakeAdsSdk()..updateDelay = answer.future;
      final ads = Ads(sdk, fullVersion: false);
      var started = false;
      ads.start().then((_) => started = true);

      await tester.pump(const Duration(milliseconds: 1999));
      expect(started, isFalse);
      await tester.pump(const Duration(milliseconds: 1));
      expect(started, isTrue);
      expect(sdk.calls, contains('initialize'));

      expect(ads.privacyOptionsRequired, isFalse);

      sdk.privacyOptions = true;
      answer.complete();
      await tester.pump();
      expect(ads.privacyOptionsRequired, isTrue);
      expect(sdk.calls, isNot(contains('showConsentFormIfRequired')));
    });
  });

  test('a form that fails to load leaves the app with the consent the phone '
      'has kept', () async {
    final sdk = FakeAdsSdk();
    final ads = Ads(sdk, fullVersion: false);
    sdk.failForm = true;

    await ads.start();

    expect(
      sdk.calls,
      containsAllInOrder(['showConsentFormIfRequired', 'canRequestAds']),
    );
  });

  test('opens the privacy options form, and a form that fails changes '
      'nothing', () async {
    final sdk = FakeAdsSdk();
    final ads = Ads(sdk, fullVersion: false);
    await ads.start();

    await ads.showPrivacyOptions();
    expect(sdk.calls.last, 'showPrivacyOptionsForm');

    sdk.failForm = true;
    await expectLater(ads.showPrivacyOptions(), completes);
  });

  group('a banner', () {
    test('is there only when ads may be requested', () async {
      final refused = Ads(FakeAdsSdk()..allowed = false, fullVersion: false);
      final owned = Ads(FakeAdsSdk(), fullVersion: true);
      final free = Ads(FakeAdsSdk(), fullVersion: false);
      expect(free.newBanner(), isNull);

      await refused.start();
      await owned.start();
      await free.start();

      expect(refused.newBanner(), isNull);
      expect(owned.newBanner(), isNull);
      expect(free.newBanner(), isNotNull);
    });

    test('is asked for only once the ads SDK has started', () async {
      final started = Completer<void>();
      final sdk = FakeAdsSdk()..startDelay = started.future;
      final ads = Ads(sdk, fullVersion: false);
      await ads.start();

      ads.newBanner()!.load();
      await pumpEventQueue();
      expect(sdk.banners, isEmpty);

      started.complete();
      await pumpEventQueue();
      expect(sdk.banners, hasLength(1));
    });

    test('is asked for again only after it failed', () async {
      final sdk = FakeAdsSdk();
      final ads = Ads(sdk, fullVersion: false);
      await ads.start();
      final banner = ads.newBanner()!;

      banner.load();
      banner.load();
      await pumpEventQueue();
      expect(sdk.banners, hasLength(1));

      sdk.banners.last.fail();
      await pumpEventQueue();
      expect(banner.failed, isTrue);

      banner.load();
      await pumpEventQueue();
      expect(banner.failed, isFalse);
      expect(sdk.banners, hasLength(2));

      sdk.banners.last.succeed();
      await pumpEventQueue();
      expect(banner.view, sdk.banners.last.view);
      banner.load();
      await pumpEventQueue();
      expect(sdk.banners, hasLength(2));
    });

    test(
      'gives the ad back to the SDK, even one that comes too late',
      () async {
        final sdk = FakeAdsSdk();
        final ads = Ads(sdk, fullVersion: false);
        await ads.start();
        final shown = ads.newBanner()!..load();
        final late = ads.newBanner()!..load();
        await pumpEventQueue();

        sdk.banners.first.succeed();
        await pumpEventQueue();
        shown.dispose();
        late.dispose();
        sdk.banners.last.succeed();
        await pumpEventQueue();

        expect(sdk.banners.map((banner) => banner.disposed), [true, true]);
      },
    );
  });
}
