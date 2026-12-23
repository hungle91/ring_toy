import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// The hashed id that the consent SDK logs for a phone. A build with it treats
// that phone as one in Europe; a release build never sets it.
const _consentTestDevice = String.fromEnvironment('UMP_TEST_DEVICE');

// The most that the consent update holds the launch screen.
const _consentTimeout = Duration(seconds: 2);

// The test unit of Google for a banner of a fixed size: no build carries the
// real one yet.
const _bannerUnit = 'ca-app-pub-3940256099942544/6300978111';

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

  /// Ends once the ad can be shown, and fails when there is none.
  Future<SdkBanner> loadBanner();
}

/// A banner of 320 × 50 that is ready to show.
abstract interface class SdkBanner {
  Widget get view;
  void dispose();
}

class GoogleAdsSdk implements AdsSdk {
  const GoogleAdsSdk();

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
  Ads(this._sdk, {required this._fullVersion});

  final AdsSdk _sdk;
  final bool _fullVersion;

  late final Future<void> _initialized;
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
