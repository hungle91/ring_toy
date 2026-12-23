import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/app.dart';
import 'package:ring_toy/l10n/app_localizations.dart';
import 'package:ring_toy/services/purchases.dart';
import 'package:ring_toy/services/storage.dart';
import 'package:ring_toy/ui/components/app_button.dart';
import 'package:ring_toy/ui/components/app_dialog.dart';
import 'package:ring_toy/ui/paywall_dialog.dart';
import 'package:ring_toy/ui/tokens.dart';

import 'fakes.dart';

const _unavailable = 'Không kết nối được cửa hàng. Thử lại sau.';
const _failed = 'Giao dịch chưa thành công. Thử lại sau.';
const _none = 'Không tìm thấy giao dịch nào.';

void main() {
  // The test font is much wider than Nunito.
  setUpAll(
    () => (FontLoader(
      AppText.family,
    )..addFont(rootBundle.load('assets/fonts/Nunito.ttf'))).load(),
  );

  late FakeStore store;
  setUp(() {
    useStored();
    store = FakeStore();
  });

  /// A page whose “open” and “restore” open the dialog as the home screen and
  /// the settings do. Returns the purchases, once the store has answered the
  /// app as it opened.
  Future<Purchases> pumpPage(WidgetTester tester) async {
    final purchases = Purchases(store, await Storage.load());
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Column(
            children: [
              TextButton(
                onPressed: () => showFullVersionDialog(context, purchases),
                child: const Text('open'),
              ),
              TextButton(
                onPressed: () =>
                    showFullVersionDialog(context, purchases, restore: true),
                child: const Text('restore'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    return purchases;
  }

  /// A spinner never settles, so the dialog is given the time it takes to
  /// open or close instead: a frame after which the answer of the store has
  /// reached the app, the frame that starts the motion, the motion to just
  /// past its end, and the frame on which a closed dialog leaves.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
    await tester.pump(AppMotion.base + const Duration(milliseconds: 1));
    await tester.pump();
  }

  Future<Purchases> openDialog(WidgetTester tester) async {
    final purchases = await pumpPage(tester);
    await tester.tap(find.text('open'));
    await settle(tester);
    return purchases;
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await settle(tester);
  }

  AppButton button(WidgetTester tester, int index) =>
      tester.widget(find.byType(AppButton).at(index));

  /// Which of Mua, Khôi phục and Để sau take a tap.
  List<bool> enabled(WidgetTester tester) => [
    for (var i = 0; i < 3; i++) button(tester, i).onPressed != null,
  ];

  Color? colorOf(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  testWidgets('shows what the full version gives and the price of the '
      'store', (tester) async {
    await openDialog(tester);

    expect(find.text('Bản đầy đủ'), findsOneWidget);
    expect(find.text('Gỡ toàn bộ quảng cáo'), findsOneWidget);
    expect(find.text('Mở chế độ Xếp màu'), findsOneWidget);
    expect(find.text('Mua một lần, dùng mãi.'), findsOneWidget);
    expect(find.text('Mua · 69.000 ₫'), findsOneWidget);
    expect(enabled(tester), [true, true, true]);
  });

  testWidgets('while the price loads, Mua is disabled and shows a spinner', (
    tester,
  ) async {
    final price = Completer<void>();
    store.priceDelay = price.future;
    await openDialog(tester);

    expect(button(tester, 0).busy, isTrue);
    expect(enabled(tester), [false, true, true]);

    price.complete();
    await settle(tester);
    expect(find.text('Mua · 69.000 ₫'), findsOneWidget);
    expect(button(tester, 0).busy, isFalse);
  });

  testWidgets('without the store, says so in the danger color and disables '
      'Mua', (tester) async {
    store.down = true;
    await openDialog(tester);

    expect(colorOf(tester, _unavailable), AppColors.danger);
    expect(button(tester, 0).busy, isFalse);
    expect(enabled(tester), [false, true, true]);
  });

  testWidgets('a store that does not sell the product is a store out of '
      'reach', (tester) async {
    store.price = null;
    await openDialog(tester);

    expect(find.text(_unavailable), findsOneWidget);
    expect(enabled(tester), [false, true, true]);
  });

  testWidgets('during a purchase the three buttons are disabled and Mua '
      'shows a spinner', (tester) async {
    await openDialog(tester);
    await tap(tester, 'Mua · 69.000 ₫');

    expect(store.buys, 1);
    expect(button(tester, 0).busy, isTrue);
    expect(enabled(tester), [false, false, false]);
  });

  testWidgets('a purchase that goes through closes the dialog and unlocks '
      'the full version', (tester) async {
    final purchases = await openDialog(tester);
    await tap(tester, 'Mua · 69.000 ₫');

    store.send(PurchaseStatus.purchased);
    await settle(tester);

    expect(find.byType(AppDialog), findsNothing);
    expect(find.text('open'), findsOneWidget);
    expect(purchases.fullVersion, isTrue);
    expect(store.completed, hasLength(1));
  });

  testWidgets('a purchase that fails keeps the dialog and says so', (
    tester,
  ) async {
    final purchases = await openDialog(tester);
    await tap(tester, 'Mua · 69.000 ₫');

    store.send(PurchaseStatus.error, productID: '');
    await settle(tester);

    expect(colorOf(tester, _failed), AppColors.danger);
    expect(enabled(tester), [true, true, true]);
    expect(purchases.fullVersion, isFalse);
  });

  testWidgets('a purchase sheet that does not open is a purchase that '
      'fails', (tester) async {
    await openDialog(tester);
    store.down = true;
    await tap(tester, 'Mua · 69.000 ₫');

    expect(find.text(_failed), findsOneWidget);
    expect(enabled(tester), [true, true, true]);
  });

  testWidgets('a purchase the player cancels keeps the dialog and says '
      'nothing', (tester) async {
    await openDialog(tester);
    await tap(tester, 'Mua · 69.000 ₫');

    store.send(PurchaseStatus.canceled, productID: '');
    await settle(tester);

    expect(find.byType(AppDialog), findsOneWidget);
    expect(find.text(_failed), findsNothing);
    expect(enabled(tester), [true, true, true]);
  });

  testWidgets('a purchase that waits for the payment says nothing, and '
      'unlocks the full version once it is paid', (tester) async {
    final purchases = await openDialog(tester);
    await tap(tester, 'Mua · 69.000 ₫');

    store.send(PurchaseStatus.pending);
    await settle(tester);
    expect(find.text(_failed), findsNothing);
    expect(enabled(tester), [true, true, true]);
    expect(purchases.fullVersion, isFalse);

    store.send(PurchaseStatus.purchased);
    await settle(tester);
    expect(find.byType(AppDialog), findsNothing);
    expect(purchases.fullVersion, isTrue);
  });

  testWidgets('a restore that finds the purchase closes the dialog and '
      'unlocks the full version', (tester) async {
    final purchases = await openDialog(tester);
    store.owned = true;
    await tap(tester, 'Khôi phục giao dịch');

    expect(find.byType(AppDialog), findsNothing);
    expect(purchases.fullVersion, isTrue);
  });

  testWidgets('a restore that finds nothing says so, not as an error', (
    tester,
  ) async {
    await openDialog(tester);
    await tap(tester, 'Khôi phục giao dịch');

    expect(colorOf(tester, _none), isNot(AppColors.danger));
    expect(enabled(tester), [true, true, true]);
  });

  testWidgets('a restore without the store says that the store is out of '
      'reach', (tester) async {
    await openDialog(tester);
    store.down = true;
    await tap(tester, 'Khôi phục giao dịch');

    expect(find.text(_unavailable), findsOneWidget);
    expect(enabled(tester), [true, true, true]);
  });

  testWidgets('opened to restore, it restores at once', (tester) async {
    final purchases = await pumpPage(tester);
    await tap(tester, 'restore');
    expect(find.text(_none), findsOneWidget);

    await tap(tester, 'Để sau');
    store.owned = true;
    await tap(tester, 'restore');
    expect(find.byType(AppDialog), findsNothing);
    expect(purchases.fullVersion, isTrue);
  });

  testWidgets('a restore by a player who owns the full version closes the '
      'dialog', (tester) async {
    store.owned = true;
    final purchases = await pumpPage(tester);
    expect(purchases.fullVersion, isTrue);

    await tap(tester, 'restore');

    expect(find.byType(AppDialog), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('opens again without the last notice', (tester) async {
    await openDialog(tester);
    await tap(tester, 'Khôi phục giao dịch');
    expect(find.text(_none), findsOneWidget);

    await tap(tester, 'Để sau');
    expect(find.byType(AppDialog), findsNothing);
    await tap(tester, 'open');

    expect(find.text(_none), findsNothing);
    expect(find.text('Mua · 69.000 ₫'), findsOneWidget);
  });

  testWidgets('asks the store for the price each time it opens', (
    tester,
  ) async {
    await openDialog(tester);
    await tap(tester, 'Để sau');

    store.down = true;
    await tap(tester, 'open');

    expect(find.text(_unavailable), findsOneWidget);
    expect(enabled(tester), [false, true, true]);
  });

  testWidgets('a tap outside closes it during a purchase', (tester) async {
    await openDialog(tester);
    await tap(tester, 'Mua · 69.000 ₫');

    await tester.tapAt(const Offset(5, 5));
    await settle(tester);

    expect(find.byType(AppDialog), findsNothing);
  });

  testWidgets('a purchase that goes through while the dialog closes leaves '
      'the page under it', (tester) async {
    final purchases = await openDialog(tester);
    await tap(tester, 'Mua · 69.000 ₫');

    await tester.binding.handlePopRoute();
    await tester.pump();
    store.send(PurchaseStatus.purchased);
    await settle(tester);
    // A page that was closed too would be gone by now.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(purchases.fullVersion, isTrue);
    expect(find.byType(AppDialog), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('the back button of Android closes it, even during a '
      'purchase, which still unlocks the full version', (tester) async {
    final purchases = await openDialog(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(AppDialog), findsNothing);

    await tap(tester, 'open');
    await tap(tester, 'Mua · 69.000 ₫');
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(AppDialog), findsNothing);

    store.send(PurchaseStatus.purchased);
    await settle(tester);
    expect(purchases.fullVersion, isTrue);
    expect(find.text('open'), findsOneWidget);
  });
}
