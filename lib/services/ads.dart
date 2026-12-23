import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

// The hashed id that the consent SDK logs for a phone. A build with it treats
// that phone as one in Europe; a release build never sets it.
const _consentTestDevice = String.fromEnvironment('UMP_TEST_DEVICE');

// The most that the consent update holds the launch screen.
const _consentTimeout = Duration(seconds: 2);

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
  Future<void> initialize() => MobileAds.instance.initialize();

  // The SDK calls it inside its own call, whose future then fails.
  static void _failOn(FormError? error) {
    if (error != null) throw error;
  }
}

/// The ads of the free version. [start] runs the consent steps in the order
/// that Google asks for, and a player who owns the full version as the app
/// opens never reaches the SDK.
class Ads {
  Ads(this._sdk, {required this._fullVersion});

  final AdsSdk _sdk;
  final bool _fullVersion;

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
      if (_canRequestAds) _sdk.initialize().ignore();
    } on Object {
      // No ads until the app opens again.
    }
  }

  Future<void> _readPrivacyOptions() async =>
      _privacyOptionsRequired = await _sdk.privacyOptionsRequired();

  Future<void> showPrivacyOptions() async {
    if (_fullVersion) return;
    try {
      await _sdk.showPrivacyOptionsForm();
    } on Object {
      // Not shown.
    }
  }
}
