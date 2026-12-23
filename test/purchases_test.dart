import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:ring_toy/services/purchases.dart';
import 'package:ring_toy/services/storage.dart';

import 'fakes.dart';

void main() {
  late FakeStore store;
  setUp(() {
    useStored();
    store = FakeStore();
  });

  /// Opens the app: the purchases, once the store has answered.
  Future<Purchases> open() async {
    final purchases = Purchases(store, await Storage.load());
    await pumpEventQueue();
    return purchases;
  }

  group('when the app opens', () {
    test('the full version is locked on a new phone', () async {
      expect((await open()).fullVersion, isFalse);
    });

    test('a purchase the store knows of unlocks it, and stays after the app '
        'opens again without the store', () async {
      store.owned = true;
      expect((await open()).fullVersion, isTrue);
      expect(store.completed, hasLength(1));

      store.down = true;
      expect((await open()).fullVersion, isTrue);
    });

    test('it is unlocked at once from what the phone has stored', () async {
      useStored({'entitlement_full': true});
      store.owned = true;
      expect(Purchases(store, await Storage.load()).fullVersion, isTrue);
    });

    test('a purchase the store no longer knows of, as after a refund, locks '
        'it again', () async {
      useStored({'entitlement_full': true});
      final purchases = await open();
      expect(purchases.fullVersion, isFalse);
      expect((await Storage.load()).fullVersion, isFalse);
    });

    test('a purchase that Google Play lists before it is paid unlocks '
        'nothing', () async {
      store
        ..owned = true
        ..unpaid = true;
      expect((await open()).fullVersion, isFalse);
      expect(store.completed, isEmpty);
    });

    test('a purchase started before the store has answered goes on when it '
        'answers', () async {
      final answer = Completer<void>();
      store.restoreDelay = answer.future;
      final purchases = await open();
      await purchases.loadPrice();
      await purchases.buy();
      expect(purchases.processing, isTrue);

      answer.complete();
      await pumpEventQueue();
      expect(purchases.processing, isTrue);
      expect(purchases.notice, isNull);

      store.send(PurchaseStatus.purchased);
      await pumpEventQueue();
      expect(purchases.fullVersion, isTrue);
      expect(purchases.processing, isFalse);
    });

    test('a purchase of another product unlocks nothing', () async {
      final purchases = await open();
      store.send(PurchaseStatus.purchased, productID: 'other');
      await pumpEventQueue();
      expect(purchases.fullVersion, isFalse);
    });
  });
}
