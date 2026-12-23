import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/services/ads.dart';
import 'package:ring_toy/services/storage.dart';

import 'fakes.dart';

void main() {
  interstitialRuleTests();
  interstitialTests();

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

  test(
    'a full-screen ad is asked for only once the ads SDK has started',
    () async {
      useStored({'rounds_completed': 2});
      final started = Completer<void>();
      final sdk = FakeAdsSdk()..startDelay = started.future;
      await Ads(sdk, fullVersion: false, storage: await Storage.load()).start();
      await pumpEventQueue();
      expect(sdk.calls, isNot(contains('loadInterstitial')));

      started.complete();
      await pumpEventQueue();
      expect(sdk.calls, contains('loadInterstitial'));
    },
  );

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

void interstitialRuleTests() {
  final noon = DateTime(2026, 12, 23, 12);

  bool show(int rounds, {int atLastAd = 0, Duration? sinceLastAd}) =>
      shouldShowInterstitial(
        roundsCompleted: rounds,
        roundsAtLastAd: atLastAd,
        lastAdClosedAt: sinceLastAd == null ? null : noon.subtract(sinceLastAd),
        now: noon,
      );

  group('the full-screen ad rule', () {
    test('shows no ad after the first 2 completed rounds', () {
      expect(show(1), isFalse);
      expect(show(2), isFalse);
      expect(show(3), isTrue);
    });

    test('shows at most one ad for every 3 completed rounds', () {
      const long = Duration(hours: 1);
      expect(show(4, atLastAd: 3, sinceLastAd: long), isFalse);
      expect(show(5, atLastAd: 3, sinceLastAd: long), isFalse);
      expect(show(6, atLastAd: 3, sinceLastAd: long), isTrue);
    });

    test('shows no ad within 3 minutes of the last one', () {
      expect(
        show(6, atLastAd: 3, sinceLastAd: const Duration(seconds: 179)),
        isFalse,
      );
      expect(
        show(6, atLastAd: 3, sinceLastAd: const Duration(minutes: 3)),
        isTrue,
      );
    });

    test('shows after the next round an ad that a round went without', () {
      expect(show(4), isTrue);
      expect(
        show(7, atLastAd: 3, sinceLastAd: const Duration(minutes: 3)),
        isTrue,
      );
    });
  });
}

void interstitialTests() {
  group('the full-screen ad', () {
    late DateTime now;
    late FakeAdsSdk sdk;
    late Ads ads;

    /// Opens the app of a player who has completed [rounds] rounds.
    Future<void> open({int rounds = 0, bool fullVersion = false}) async {
      useStored({'rounds_completed': rounds});
      ads = Ads(
        sdk,
        fullVersion: fullVersion,
        storage: await Storage.load(),
        now: () => now,
      );
      await ads.start();
    }

    /// Completes a round and leaves its result. Returns whether an ad showed.
    Future<bool> playRound() async {
      final shown = sdk.calls.where((call) => call == 'showInterstitial');
      final before = shown.length;
      ads.roundCompleted();
      await pumpEventQueue();
      await ads.showAfterRound();
      return shown.length > before;
    }

    setUp(() {
      now = DateTime(2026, 12, 23, 12);
      sdk = FakeAdsSdk();
    });

    test('shows after rounds 3 and 6 of a new player', () async {
      await open();
      final shown = <bool>[];
      for (var round = 1; round <= 6; round++) {
        shown.add(await playRound());
        now = now.add(const Duration(minutes: 2));
      }
      expect(shown, [false, false, true, false, false, true]);
    });

    test('is loaded only for the round that may show it', () async {
      await open();
      ads.roundCompleted();
      await pumpEventQueue();
      expect(sdk.calls, isNot(contains('loadInterstitial')));

      ads.roundCompleted();
      await pumpEventQueue();
      expect(sdk.calls, contains('loadInterstitial'));
    });

    test('is loaded as the app opens when the next round may show it, and '
        'the rounds are kept between openings', () async {
      await open(rounds: 2);
      await pumpEventQueue();
      expect(sdk.calls, contains('loadInterstitial'));
      expect(await playRound(), isTrue);

      sdk = FakeAdsSdk();
      ads = Ads(sdk, fullVersion: false, storage: await Storage.load());
      await ads.start();
      expect(await playRound(), isFalse);
    });

    test('waits for 3 minutes after the last one was closed', () async {
      await open(rounds: 2);
      expect(await playRound(), isTrue);

      now = now.add(const Duration(minutes: 1));
      expect(await playRound(), isFalse);
      expect(await playRound(), isFalse);
      expect(await playRound(), isFalse);

      now = now.add(const Duration(minutes: 2));
      expect(await playRound(), isTrue);
    });

    test('that is not loaded yet does not hold the player, and the next '
        'round tries again', () async {
      sdk.failInterstitialLoad = true;
      await open(rounds: 2);
      expect(await playRound(), isFalse);

      sdk.failInterstitialLoad = false;
      expect(await playRound(), isTrue);
    });

    test('that cannot be shown does not hold the player', () async {
      sdk.failInterstitialShow = true;
      await open(rounds: 2);
      await playRound();

      sdk.failInterstitialShow = false;
      expect(await playRound(), isTrue);
    });

    test('ends only once the ad is closed', () async {
      final closed = Completer<void>();
      sdk.interstitialClosed = closed.future;
      await open(rounds: 2);
      ads.roundCompleted();
      await pumpEventQueue();

      var ended = false;
      final showing = ads.showAfterRound().then((_) => ended = true);
      await pumpEventQueue();
      expect(ended, isFalse);

      closed.complete();
      await showing;
      expect(ended, isTrue);
    });

    test(
      'is never loaded without the consent, though the rounds count',
      () async {
        sdk.allowed = false;
        await open(rounds: 2);
        expect(await playRound(), isFalse);
        expect(sdk.calls, isNot(contains('loadInterstitial')));
        expect((await Storage.load()).roundsCompleted, 3);
      },
    );

    test(
      'never reaches the SDK for a player who owns the full version',
      () async {
        await open(rounds: 5, fullVersion: true);
        expect(await playRound(), isFalse);
        expect(sdk.calls, isEmpty);
      },
    );
  });
}
