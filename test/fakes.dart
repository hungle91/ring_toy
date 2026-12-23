import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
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
