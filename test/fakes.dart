import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:ring_toy/services/ads.dart';
import 'package:ring_toy/services/audio.dart';
import 'package:ring_toy/services/haptics.dart';
import 'package:ring_toy/services/purchases.dart';
import 'package:ring_toy/services/screen_awake.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Keeps the sounds it is asked to play, in order.
class FakeAudio implements Audio {
  final played = <String>[];
  final tachVolumes = <double>[];

  @override
  void bup() => played.add('bup');

  @override
  void tach(double volume) {
    played.add('tach');
    tachVolumes.add(volume);
  }

  @override
  void cach() => played.add('cach');

  @override
  void win() => played.add('win');

  @override
  void chime() => played.add('chime');
}

/// Keeps the vibrations it is asked to play, in order.
class FakeHaptics implements Haptics {
  final played = <String>[];

  @override
  void light() => played.add('light');

  @override
  void medium() => played.add('medium');

  @override
  void strong() => played.add('strong');
}

class FakeScreenAwake implements ScreenAwake {
  var kept = false;

  @override
  Future<void> keep(bool awake) async => kept = awake;
}

/// Makes [data] what the phone has stored.
void useStored([Map<String, Object> data = const {}]) {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData(data);
}

/// Records the calls to the platform, such as the one that leaves the app.
List<String> recordPlatformCalls(WidgetTester tester) {
  final calls = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    calls.add(call.method);
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return calls;
}

/// An ads SDK that the test drives. It keeps what it is asked, in order.
class FakeAdsSdk implements AdsSdk {
  final calls = <String>[];

  /// Whether ads may be requested, as the consent of this opening of the app
  /// or of an earlier one says.
  var allowed = true;

  /// Whether the player lives where the privacy options have to be offered.
  var privacyOptions = false;

  /// When set, the consent update is answered only after it.
  Future<void>? updateDelay;

  /// Out of reach, as without a network: the consent update fails.
  var down = false;

  /// The forms fail to load.
  var failForm = false;

  @override
  Future<void> requestConsentInfoUpdate() async {
    calls.add('requestConsentInfoUpdate');
    await updateDelay;
    if (down) throw StateError('down');
  }

  @override
  Future<void> showConsentFormIfRequired() async {
    calls.add('showConsentFormIfRequired');
    if (failForm) throw StateError('form');
  }

  @override
  Future<bool> canRequestAds() async {
    calls.add('canRequestAds');
    return allowed;
  }

  @override
  Future<bool> privacyOptionsRequired() async {
    calls.add('privacyOptionsRequired');
    return privacyOptions;
  }

  @override
  Future<void> showPrivacyOptionsForm() async {
    calls.add('showPrivacyOptionsForm');
    if (failForm) throw StateError('form');
  }

  /// When set, the SDK has started only after it.
  Future<void>? startDelay;

  /// Every banner fails at once, as without a network.
  var noAds = false;

  /// The banners asked for so far, oldest first. The test answers each.
  final banners = <FakeBannerRequest>[];

  @override
  Future<void> initialize() async {
    calls.add('initialize');
    await startDelay;
  }

  @override
  Future<SdkBanner> loadBanner() {
    calls.add('loadBanner');
    final request = FakeBannerRequest();
    banners.add(request);
    if (noAds) request.fail();
    return request._answer.future;
  }

  /// No full-screen ad can be loaded.
  var failInterstitialLoad = false;

  /// The loaded full-screen ad cannot be shown.
  var failInterstitialShow = false;

  /// When set, the full-screen ad stays open until it.
  Future<void>? interstitialClosed;

  var _interstitialReady = false;

  @override
  Future<void> loadInterstitial() async {
    calls.add('loadInterstitial');
    if (failInterstitialLoad) throw StateError('no fill');
    _interstitialReady = true;
  }

  @override
  Future<void> showInterstitial() async {
    calls.add('showInterstitial');
    if (!_interstitialReady) throw StateError('not loaded');
    _interstitialReady = false;
    if (failInterstitialShow) throw StateError('show');
    await interstitialClosed;
  }
}

class FakeBannerRequest implements SdkBanner {
  final _answer = Completer<SdkBanner>();
  var disposed = false;

  void succeed() => _answer.complete(this);

  /// As without a network, or when Google has no ad to show.
  void fail() => _answer.completeError(StateError('no ad'));

  @override
  late final Widget view = SizedBox.expand(key: ObjectKey(this));

  @override
  void dispose() => disposed = true;
}

/// A store that the test drives. It answers a restore at once, as Google Play
/// does, and a purchase only when the test calls [send].
class FakeStore implements InAppPurchase {
  final _updates = StreamController<List<PurchaseDetails>>.broadcast();

  /// The price of the full version, or `null` when the store does not sell it.
  String? price = '69.000 ₫';

  /// Whether the account of the player owns the full version.
  var owned = false;

  /// The payment of what the player [owned] is still awaited. Google Play
  /// lists such a purchase with the paid ones.
  var unpaid = false;

  /// When set, a restore is answered only after it.
  Future<void>? restoreDelay;

  /// Out of reach, as without a network: every call fails.
  var down = false;

  /// When set, the price comes only after it.
  Future<void>? priceDelay;

  var buys = 0;
  final completed = <PurchaseDetails>[];

  /// Reports a purchase of [productID] in [status]. Google Play gives no
  /// product with an error or a cancellation.
  void send(PurchaseStatus status, {String productID = Purchases.productId}) =>
      _updates.add([_purchase(status, productID)]);

  PurchaseDetails _purchase(PurchaseStatus status, String productID) =>
      PurchaseDetails(
        productID: productID,
        status: status,
        transactionDate: null,
        verificationData: PurchaseVerificationData(
          localVerificationData: '',
          serverVerificationData: '',
          source: 'fake',
        ),
      )..pendingCompletePurchase = status != PurchaseStatus.pending;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _updates.stream;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async {
    await priceDelay;
    if (down) throw PlatformException(code: 'down');
    final price = this.price;
    return ProductDetailsResponse(
      productDetails: [
        if (price != null)
          for (final id in ids)
            ProductDetails(
              id: id,
              title: '',
              description: '',
              price: price,
              rawPrice: 0,
              currencyCode: '',
            ),
      ],
      notFoundIDs: price == null ? ids.toList() : [],
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    buys++;
    return !down;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async =>
      completed.add(purchase);

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    await restoreDelay;
    if (down) throw PlatformException(code: 'down');
    _updates.add([
      if (owned && unpaid)
        ...GooglePlayPurchaseDetails.fromPurchase(
          const PurchaseWrapper(
            orderId: '',
            packageName: '',
            purchaseTime: 0,
            purchaseToken: '',
            signature: '',
            products: [Purchases.productId],
            isAutoRenewing: false,
            originalJson: '',
            isAcknowledged: false,
            purchaseState: PurchaseStateWrapper.pending,
          ),
        ).map((purchase) => purchase..status = PurchaseStatus.restored)
      else if (owned)
        _purchase(PurchaseStatus.restored, Purchases.productId),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
