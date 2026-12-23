import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'storage.dart';

// The hashed id that the consent SDK logs for a phone. A build with it treats
// that phone as one in Europe; a release build never sets it.
const _consentTestDevice = String.fromEnvironment('UMP_TEST_DEVICE');

// The most that the consent update holds the launch screen.
const _consentTimeout = Duration(seconds: 2);

// The real ad units of docs/admob-ids.md are for release builds; debug and
// profile builds use the test units of Google.
const _bannerUnit = kReleaseMode
    ? 'ca-app-pub-6788084596628041/7268181425'
    : 'ca-app-pub-3940256099942544/6300978111';
const _interstitialAdUnit = kReleaseMode
    ? 'ca-app-pub-6788084596628041/3052595086'
    : 'ca-app-pub-3940256099942544/1033173712';

// The most that a full-screen ad may take to open.
const _interstitialShowTimeout = Duration(seconds: 5);

const _roundsPerInterstitial = 3;
const _interstitialGap = Duration(minutes: 3);

/// The frequency rule of docs/06-release.md: whether a full-screen ad may
/// follow the Classic round that was just completed.
bool shouldShowInterstitial({
  required int roundsCompleted,
  required int roundsAtLastAd,
  required DateTime? lastAdClosedAt,
  required DateTime now,
}) =>
    roundsCompleted - roundsAtLastAd >= _roundsPerInterstitial &&
    (lastAdClosedAt == null ||
        now.difference(lastAdClosedAt) >= _interstitialGap);

/// What [Ads] needs from the ads SDK of Google and from its consent part.
abstract interface class AdsSdk {
  /// Asks Google whether the player has to be asked for consent. Fails when
  /// Google cannot be reached.
  Future<void> requestConsentInfoUpdate();

  /// Shows the consent form if the player has to answer it, and ends once it
  /// is closed.
  Future<void> showConsentFormIfRequired();

  /// Goes by the last consent that the phone has kept, even one of an earlier
  /// opening of the app.
  Future<bool> canRequestAds();

  Future<bool> privacyOptionsRequired();

  /// Ends once the form is closed.
  Future<void> showPrivacyOptionsForm();

  Future<void> initialize();

  /// Ends once a full-screen ad is ready. Fails when none could be loaded.
  Future<void> loadInterstitial();

  /// Ends once the loaded full-screen ad is closed. Fails when there is none
  /// or it cannot be shown; the ad is gone either way.
  Future<void> showInterstitial();

  /// Ends once the ad can be shown, and fails when there is none.
  Future<SdkBanner> loadBanner();
}

/// A banner of 320 × 50 that is ready to show.
abstract interface class SdkBanner {
  Widget get view;
  void dispose();
}

class GoogleAdsSdk implements AdsSdk {
  InterstitialAd? _interstitial;

  @override
  Future<void> requestConsentInfoUpdate() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(
        consentDebugSettings: _consentTestDevice.isEmpty
            ? null
            : ConsentDebugSettings(
                debugGeography: DebugGeography.debugGeographyEea,
                testIdentifiers: [_consentTestDevice],
              ),
      ),
      done.complete,
      done.completeError,
    );
    return done.future;
  }

  @override
  Future<void> showConsentFormIfRequired() =>
      ConsentForm.loadAndShowConsentFormIfRequired(_failOn);

  @override
  Future<bool> canRequestAds() => ConsentInformation.instance.canRequestAds();

  @override
  Future<bool> privacyOptionsRequired() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  @override
  Future<void> showPrivacyOptionsForm() =>
      ConsentForm.showPrivacyOptionsForm(_failOn);

  @override
  Future<void> initialize() async {
    // Before the start, so that it holds for every ad.
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg),
    );
    await MobileAds.instance.initialize();
  }

  @override
  Future<SdkBanner> loadBanner() async {
    final done = Completer<SdkBanner>();
    // A unit that refreshes itself calls the listener again for each new ad,
    // and keeps the last one when that fails.
    await BannerAd(
      size: AdSize.banner,
      adUnitId: _bannerUnit,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!done.isCompleted) done.complete(_GoogleBanner(ad as BannerAd));
        },
        onAdFailedToLoad: (ad, error) {
          if (done.isCompleted) return;
          ad.dispose();
          done.completeError(error);
        },
      ),
    ).load();
    return done.future;
  }

  @override
  Future<void> loadInterstitial() {
    final done = Completer<void>();
    InterstitialAd.load(
      adUnitId: _interstitialAdUnit,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitial = ad;
          done.complete();
        },
        onAdFailedToLoad: done.completeError,
      ),
    );
    return done.future;
  }

  @override
  Future<void> showInterstitial() async {
    final ad = _interstitial;
    if (ad == null) throw StateError('No full-screen ad is loaded.');
    _interstitial = null;
    final shown = Completer<void>();
    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => shown.complete(),
      onAdFailedToShowFullScreenContent: (_, error) =>
          shown.completeError(error),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        closed.complete();
      },
    );
    try {
      await ad.show();
      // The SDK tells nothing when it has no activity to show the ad on.
      await shown.future.timeout(_interstitialShowTimeout);
    } on Object {
      ad.dispose();
      rethrow;
    }
    await closed.future;
  }

  // The SDK calls it inside its own call, whose future then fails.
  static void _failOn(FormError? error) {
    if (error != null) throw error;
  }
}

class _GoogleBanner implements SdkBanner {
  _GoogleBanner(this._ad);

  final BannerAd _ad;

  @override
  late final Widget view = AdWidget(ad: _ad);

  @override
  void dispose() => _ad.dispose();
}

/// One place for a banner, from the request to the ad on screen.
class AdBanner extends ChangeNotifier {
  AdBanner._(this._request);

  final Future<SdkBanner> Function() _request;

  SdkBanner? _ad;
  var _loading = false;
  var _failed = false;
  var _disposed = false;

  /// The ad, once it is loaded.
  Widget? get view => _ad?.view;

  /// The last request brought no ad.
  bool get failed => _failed;

  /// Asks for an ad, unless there is one or it is already on its way. Never
  /// fails.
  Future<void> load() async {
    if (_ad != null || _loading) return;
    _loading = true;
    _failed = false;
    notifyListeners();
    try {
      final ad = await _request();
      if (_disposed) return ad.dispose();
      _ad = ad;
    } on Object {
      _failed = true;
    }
    _loading = false;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _ad?.dispose();
    super.dispose();
  }
}

/// The ads of the free version. [start] runs the consent steps in the order
/// that Google asks for, and a player who owns the full version as the app
/// opens never reaches the SDK.
class Ads {
  Ads(
    this._sdk, {
    required this._fullVersion,
    this._storage,
    this._now = DateTime.now,
  });

  final AdsSdk _sdk;
  final bool _fullVersion;

  late final Future<void> _initialized;

  /// Counts the rounds for the full-screen ad. Without it there is none.
  final Storage? _storage;
  final DateTime Function() _now;

  var _interstitialLoading = false;
  var _interstitialLoaded = false;
  // Only of this run: after the app opens again, the rounds still space the
  // ads out.
  DateTime? _lastAdClosedAt;

  var _canRequestAds = false;
  var _privacyOptionsRequired = false;

  /// Whether ads may be loaded. Stays false until [start] ends.
  bool get canRequestAds => _canRequestAds;

  /// Whether the settings have to offer [showPrivacyOptions].
  bool get privacyOptionsRequired => _privacyOptionsRequired;

  /// Ends once the consent form, if there was one, is closed. Never fails.
  Future<void> start() async {
    if (_fullVersion) return;
    final update = _sdk.requestConsentInfoUpdate();
    try {
      await update.timeout(_consentTimeout);
      await _sdk.showConsentFormIfRequired();
    } on TimeoutException {
      // No form for an answer that comes late, so that it never opens over a
      // round. The answer still tells whether the settings need their row.
      update.then((_) => _readPrivacyOptions()).ignore();
    } on Object {
      // No form this time.
    }
    try {
      await _readPrivacyOptions();
      _canRequestAds = await _sdk.canRequestAds();
      if (_canRequestAds) _initialized = _sdk.initialize()..ignore();
    } on Object {
      // No ads until the app opens again.
    }
    _loadInterstitialIfDue();
  }

  /// To be called as a Classic round is won by a player without the full
  /// version.
  void roundCompleted() {
    final storage = _storage;
    if (storage == null || _fullVersion) return;
    storage.setRoundsCompleted(storage.roundsCompleted + 1).ignore();
    _loadInterstitialIfDue();
  }

  /// Shows the full-screen ad after the round of the last [roundCompleted],
  /// and ends once it is closed. Ends at once when the frequency rule allows
  /// none or none is loaded. Never fails.
  Future<void> showAfterRound() async {
    final storage = _storage;
    if (storage == null ||
        !_interstitialLoaded ||
        !shouldShowInterstitial(
          roundsCompleted: storage.roundsCompleted,
          roundsAtLastAd: storage.roundsAtLastAd,
          lastAdClosedAt: _lastAdClosedAt,
          now: _now(),
        )) {
      return;
    }
    _interstitialLoaded = false;
    try {
      await _sdk.showInterstitial();
      _lastAdClosedAt = _now();
      storage.setRoundsAtLastAd(storage.roundsCompleted).ignore();
    } on Object {
      // Not shown; the next round loads another.
    }
  }

  // Loads only when the next completed round may show the ad, so that few
  // loaded ads go unused or grow old.
  Future<void> _loadInterstitialIfDue() async {
    final storage = _storage;
    if (storage == null ||
        !_canRequestAds ||
        _interstitialLoading ||
        _interstitialLoaded ||
        !shouldShowInterstitial(
          roundsCompleted: storage.roundsCompleted + 1,
          roundsAtLastAd: storage.roundsAtLastAd,
          lastAdClosedAt: null,
          now: _now(),
        )) {
      return;
    }
    _interstitialLoading = true;
    try {
      await _initialized;
      await _sdk.loadInterstitial();
      _interstitialLoaded = true;
    } on Object {
      // The next completed round tries again.
    } finally {
      _interstitialLoading = false;
    }
  }

  Future<void> _readPrivacyOptions() async =>
      _privacyOptionsRequired = await _sdk.privacyOptionsRequired();

  /// A banner to [AdBanner.load] and to dispose of, or `null` while ads may
  /// not be loaded.
  AdBanner? newBanner() => _canRequestAds
      ? AdBanner._(() => _initialized.then((_) => _sdk.loadBanner()))
      : null;

  Future<void> showPrivacyOptions() async {
    if (_fullVersion) return;
    try {
      await _sdk.showPrivacyOptionsForm();
    } on Object {
      // Not shown.
    }
  }
}
