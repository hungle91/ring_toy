import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import 'storage.dart';

/// What the full version dialog tells the player under its benefits.
enum PurchaseNotice { storeUnavailable, purchaseFailed, restoreNone }

enum _Action { buy, restore }

/// The full version: whether the player owns it, and buying and restoring it.
/// What the phone has stored opens the app, and the store corrects it once it
/// answers; while the store cannot be reached, the stored value stands.
class Purchases extends ChangeNotifier {
  Purchases(this._store, this._storage) : _fullVersion = _storage.fullVersion {
    _updates = _store.purchaseStream.listen(_onUpdates, onError: (Object _) {});
    _askStore();
  }

  static const productId = 'ringtoy_full_unlock';

  final InAppPurchase _store;
  final Storage _storage;
  late final StreamSubscription<List<PurchaseDetails>> _updates;

  bool _fullVersion;
  ProductDetails? _product;
  var _loadingPrice = false;
  // What the player started and the store has not answered yet.
  _Action? _action;
  // The next list from the store is all that the player owns. The app asks
  // for it as it opens too, which is not an action of the player.
  var _restoring = false;
  PurchaseNotice? _notice;

  bool get fullVersion => _fullVersion;

  /// In the currency of the player, or `null` until the store gives it.
  String? get price => _product?.price;
  bool get loadingPrice => _loadingPrice;

  /// A purchase or a restore that the player started is under way.
  bool get processing => _action != null;
  PurchaseNotice? get notice => _notice;

  /// For the full version dialog as it opens: drops the last notice and asks
  /// for the price again, so that a store out of reach shows at once.
  Future<void> loadPrice() async {
    _notice = null;
    if (_loadingPrice) return notifyListeners();
    _product = null;
    _loadingPrice = true;
    notifyListeners();
    try {
      final response = await _store.queryProductDetails({productId});
      _product = response.productDetails
          .where((product) => product.id == productId)
          .firstOrNull;
    } on Object {
      // No price, as when the store does not sell the product.
    }
    _loadingPrice = false;
    if (_product == null) _notice = PurchaseNotice.storeUnavailable;
    notifyListeners();
  }

  /// Opens the purchase sheet of the store. How it ends comes in
  /// [_onUpdates].
  Future<void> buy() async {
    final product = _product;
    if (product == null || processing) return;
    _action = _Action.buy;
    _notice = null;
    notifyListeners();
    var opened = false;
    try {
      opened = await _store.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
    } on Object {
      // Not opened.
    }
    if (opened) return;
    _action = null;
    _notice = PurchaseNotice.purchaseFailed;
    notifyListeners();
  }

  Future<void> restore() {
    _action = _Action.restore;
    _notice = null;
    notifyListeners();
    return _askStore();
  }

  // shortcut: counts on the store sending a list, even an empty one, after a
  // restore, as Google Play does; check StoreKit when iOS is added.
  Future<void> _askStore() async {
    _restoring = true;
    try {
      await _store.restorePurchases();
    } on Object {
      _restoring = false;
      if (_action != _Action.restore) return;
      _action = null;
      _notice = PurchaseNotice.storeUnavailable;
      notifyListeners();
    }
  }

  void _onUpdates(List<PurchaseDetails> updates) {
    var owned = false;
    var failed = false;
    for (final update in updates) {
      switch (update.status) {
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          if (update.productID != productId || !_paid(update)) continue;
          owned = true;
          // Google Play refunds a purchase that is not acknowledged.
          if (update.pendingCompletePurchase) {
            _store.completePurchase(update).ignore();
          }
        case PurchaseStatus.error:
          failed = true;
        case PurchaseStatus.pending || PurchaseStatus.canceled:
      }
    }
    if (owned) {
      _setFullVersion(true);
      _notice = null;
      _action = null;
    } else if (_restoring) {
      _setFullVersion(false);
      if (_action == _Action.restore) {
        _notice = PurchaseNotice.restoreNone;
        _action = null;
      }
    } else {
      if (failed) _notice = PurchaseNotice.purchaseFailed;
      _action = null;
    }
    _restoring = false;
    notifyListeners();
  }

  // Google Play lists a purchase whose payment is still awaited as restored.
  static bool _paid(PurchaseDetails purchase) =>
      purchase is! GooglePlayPurchaseDetails ||
      purchase.billingClientPurchase.purchaseState == .purchased;

  void _setFullVersion(bool owned) {
    if (owned == _fullVersion) return;
    _fullVersion = owned;
    _storage.setFullVersion(owned).ignore();
  }

  @override
  void dispose() {
    _updates.cancel();
    super.dispose();
  }
}
