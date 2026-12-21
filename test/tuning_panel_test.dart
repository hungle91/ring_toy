import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/ui/tuning_panel.dart';

void main() {
  late PhysicsParams params;
  late int changes;

  Future<void> pumpPanel(WidgetTester tester, {bool open = true}) async {
    params = PhysicsParams();
    changes = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TuningPanel(params: params, onChanged: () => changes++),
        ),
      ),
    );
    if (open) {
      await tester.tap(find.text('Chỉnh'));
      await tester.pump();
    }
  }

  Finder sliderOf(String name) => find.descendant(
    of: find.byKey(ValueKey(name)),
    matching: find.byType(Slider),
  );

  testWidgets('starts closed and opens and closes with its button', (
    tester,
  ) async {
    await pumpPanel(tester, open: false);
    expect(find.byType(Slider), findsNothing);

    await tester.tap(find.text('Chỉnh'));
    await tester.pump();
    expect(find.byType(Slider), findsWidgets);

    await tester.tap(find.text('Đóng'));
    await tester.pump();
    expect(find.byType(Slider), findsNothing);
  });

  testWidgets('has a slider for every tunable and a switch for every toggle', (
    tester,
  ) async {
    await pumpPanel(tester);

    expect(find.byType(Slider), findsNWidgets(params.tunables.length));
    for (final tunable in params.tunables) {
      expect(sliderOf(tunable.name), findsOneWidget, reason: tunable.name);
    }
    expect(find.byType(Switch), findsNWidgets(params.toggles.length));
  });

  testWidgets('a slider sets its parameter between its two ends', (
    tester,
  ) async {
    await pumpPanel(tester);
    final slider = sliderOf('gravity');
    // The switches above push the first slider out of the open panel.
    await tester.ensureVisible(slider);
    await tester.pump();
    final middle = tester.getSize(slider).height / 2;

    await tester.tapAt(tester.getTopLeft(slider) + Offset(1, middle));
    await tester.pump();
    expect(params.gravity, 0);
    expect(find.text('gravity  0.00'), findsOneWidget);

    await tester.tapAt(tester.getTopRight(slider) + Offset(-1, middle));
    await tester.pump();
    expect(params.gravity, 30);
    expect(find.text('gravity  30.00'), findsOneWidget);
    expect(changes, 2);
  });

  testWidgets('the switch turns hold-to-spray on', (tester) async {
    await pumpPanel(tester);

    await tester.tap(find.widgetWithText(SwitchListTile, 'holdToSpray'));
    await tester.pump();

    expect(params.holdToSpray, isTrue);
    expect(changes, 1);
  });

  testWidgets('Chép JSON puts the current values on the clipboard', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pumpPanel(tester);
    params.gravity = 12.5;

    await tester.tap(find.text('Chép JSON'));
    await tester.pump();

    final json = jsonDecode(copied!) as Map;
    expect(json['gravity'], 12.5);
    expect(json['linearDamping'], 1.5);
    expect(json['holdToSpray'], isFalse);
    expect(json, hasLength(params.tunables.length + params.toggles.length));
  });

  testWidgets('Chép JSON confirms on its own button, covering nothing', (
    tester,
  ) async {
    await pumpPanel(tester);

    await tester.tap(find.text('Chép JSON'));
    await tester.pump();
    expect(find.widgetWithText(FilledButton, 'Đã chép'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Chép JSON'), findsOneWidget);
  });

  testWidgets('a slider writes the two decimals that it shows', (tester) async {
    await pumpPanel(tester);
    final slider = sliderOf('gravity');
    final size = tester.getSize(slider);

    await tester.tapAt(
      tester.getTopLeft(slider) + Offset(size.width / 3, size.height / 2),
    );
    await tester.pump();

    expect(params.gravity, inExclusiveRange(0, 30));
    expect(params.gravity, double.parse(params.gravity.toStringAsFixed(2)));
  });
}
