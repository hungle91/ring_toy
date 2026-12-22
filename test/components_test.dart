import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/ui/components/app_button.dart';
import 'package:ring_toy/ui/components/app_dialog.dart';
import 'package:ring_toy/ui/components/app_icon_button.dart';
import 'package:ring_toy/ui/components/app_switch_row.dart';
import 'package:ring_toy/ui/theme.dart';
import 'package:ring_toy/ui/tokens.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: buildTheme(),
    home: Scaffold(body: Center(child: child)),
  ),
);

Color? _faceColor(WidgetTester tester) {
  final face = tester.widget<Container>(
    find.descendant(
      of: find.byType(AppButton),
      matching: find.byType(Container),
    ),
  );
  return (face.decoration! as BoxDecoration).color;
}

double _faceTop(WidgetTester tester) =>
    tester.getTopLeft(find.byType(Container).last).dy -
    tester.getTopLeft(find.byType(AppButton)).dy;

double _opacity(WidgetTester tester, Type of) => tester
    .widget<Opacity>(
      find.descendant(of: find.byType(of), matching: find.byType(Opacity)),
    )
    .opacity;

void main() {
  group('AppButton', () {
    testWidgets('calls onPressed when tapped', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        AppButton.primary(label: 'Chơi', onPressed: () => taps++),
      );

      await tester.tap(find.text('Chơi'));

      expect(taps, 1);
    });

    testWidgets('the primary button sinks into its wall while pressed', (
      tester,
    ) async {
      await _pump(tester, AppButton.primary(label: 'Chơi', onPressed: () {}));
      expect(_faceColor(tester), AppColors.action);
      expect(_faceTop(tester), 0);
      final size = tester.getSize(find.byType(AppButton));
      expect(size.height, AppSize.button + AppDepth.button);

      final finger = await tester.startGesture(
        tester.getCenter(find.byType(AppButton)),
      );
      await tester.pump();
      await tester.pump(AppMotion.press);

      expect(_faceColor(tester), AppColors.actionPressed);
      expect(_faceTop(tester), AppDepth.button);
      expect(tester.getSize(find.byType(AppButton)), size);

      await finger.up();
      await tester.pump();
      await tester.pump(AppMotion.press);
      expect(_faceColor(tester), AppColors.action);
      expect(_faceTop(tester), 0);
    });

    testWidgets('the secondary button is an outline that takes a tint', (
      tester,
    ) async {
      await _pump(
        tester,
        AppButton.secondary(label: 'Thoát', onPressed: () {}),
      );
      final face = tester.widget<Container>(find.byType(Container).last);
      final decoration = face.decoration! as BoxDecoration;
      expect(decoration.color, AppColors.surface);
      expect(
        decoration.border,
        Border.all(color: AppColors.action, width: AppStroke.outline),
      );
      expect(
        tester.getSize(find.byType(AppButton)).height,
        AppSize.button + AppDepth.button,
      );

      final finger = await tester.startGesture(
        tester.getCenter(find.byType(AppButton)),
      );
      await tester.pump();
      await tester.pump(AppMotion.press);

      expect(
        _faceColor(tester),
        Color.alphaBlend(AppColors.actionTint, AppColors.surface),
      );
      expect(_faceTop(tester), 0);
      await finger.up();
    });

    testWidgets('a disabled button is dimmed, cannot be pressed and says so', (
      tester,
    ) async {
      await _pump(
        tester,
        const AppButton.primary(label: 'Chơi', onPressed: null),
      );

      expect(_opacity(tester, AppButton), AppOpacity.disabled);
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(AppButton)),
      );
      await tester.pump();
      await tester.pump(AppMotion.press);
      expect(_faceColor(tester), AppColors.action);
      await finger.up();
      expect(
        tester.getSemantics(find.byType(AppButton)),
        isSemantics(
          label: 'Chơi',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
    });

    testWidgets('an enabled button is read as a button that can be tapped', (
      tester,
    ) async {
      await _pump(tester, AppButton.primary(label: 'Chơi', onPressed: () {}));

      expect(
        tester.getSemantics(find.byType(AppButton)),
        isSemantics(
          label: 'Chơi',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
    });
  });

  group('AppIconButton', () {
    testWidgets('has a 48 point touch area and a label for screen readers', (
      tester,
    ) async {
      var taps = 0;
      await _pump(
        tester,
        AppIconButton(
          icon: Icons.settings_rounded,
          label: 'Cài đặt',
          onPressed: () => taps++,
        ),
      );

      expect(tester.getSize(find.byType(AppIconButton)), const Size.square(48));
      expect(
        tester.getSemantics(find.byType(AppIconButton)),
        isSemantics(label: 'Cài đặt', isButton: true, hasTapAction: true),
      );
      await tester.tap(find.byType(AppIconButton));
      expect(taps, 1);
    });

    testWidgets('is tinted while pressed and dimmed while disabled', (
      tester,
    ) async {
      await _pump(
        tester,
        AppIconButton(
          icon: Icons.settings_rounded,
          label: 'Cài đặt',
          onPressed: () {},
        ),
      );
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(AppIconButton)),
      );
      await tester.pump();
      await tester.pump(AppMotion.press);
      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(
        (container.decoration! as BoxDecoration).color,
        AppColors.actionTint,
      );
      await finger.up();

      await _pump(
        tester,
        const AppIconButton(
          icon: Icons.settings_rounded,
          label: 'Cài đặt',
          onPressed: null,
        ),
      );
      expect(_opacity(tester, AppIconButton), AppOpacity.disabled);
    });
  });

  group('AppSwitchRow', () {
    testWidgets('asks for the opposite value when tapped anywhere on the row', (
      tester,
    ) async {
      final asked = <bool>[];
      await _pump(
        tester,
        AppSwitchRow(label: 'Rung', value: false, onChanged: asked.add),
      );

      await tester.tap(find.text('Rung'));
      await tester.tap(find.byType(AnimatedContainer));
      await tester.tapAt(tester.getCenter(find.byType(AppSwitchRow)));

      expect(asked, [true, true, true]);
    });

    testWidgets(
      'has a 56 by 32 switch on a row at least 48 high, and is read as one '
      'switch that is on or off, with its note',
      (tester) async {
        await _pump(
          tester,
          AppSwitchRow(
            label: 'Rung',
            note: 'Ghi chú',
            value: true,
            onChanged: (_) {},
          ),
        );

        expect(
          tester.getSize(find.byType(AppSwitchRow)).height,
          greaterThanOrEqualTo(48),
        );
        final track = tester.widget<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        expect(
          track.constraints!.tighten(),
          const BoxConstraints.tightFor(
            width: AppSize.switchWidth,
            height: AppSize.switchHeight,
          ),
        );
        expect((track.decoration! as BoxDecoration).color, AppColors.action);
        expect(
          tester.getSemantics(find.byType(AppSwitchRow)),
          isSemantics(
            label: 'Rung\nGhi chú',
            isToggled: true,
            hasToggledState: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
      },
    );

    testWidgets('an off switch has the off color and the thumb on the left', (
      tester,
    ) async {
      await _pump(
        tester,
        AppSwitchRow(label: 'Rung', value: false, onChanged: (_) {}),
      );
      final track = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );

      expect((track.decoration! as BoxDecoration).color, AppColors.switchOff);
      final thumb = find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color == AppColors.switchThumb,
      );
      expect(tester.getSize(thumb), const Size(24, 24));
      expect(
        tester.getTopLeft(thumb),
        tester.getTopLeft(find.byType(AnimatedContainer)) + const Offset(4, 4),
      );
    });

    testWidgets('a disabled switch is dimmed and ignores taps', (tester) async {
      await _pump(
        tester,
        const AppSwitchRow(label: 'Rung', value: true, onChanged: null),
      );

      final dimmed = find.descendant(
        of: find.byType(AppSwitchRow),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Opacity && widget.opacity == AppOpacity.disabled,
        ),
      );
      expect(dimmed, findsOneWidget);
      await tester.tap(find.byType(AppSwitchRow));
      expect(
        tester.getSemantics(find.byType(AppSwitchRow)),
        isSemantics(
          isToggled: true,
          hasToggledState: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
    });
  });

  group('AppDialog', () {
    Future<Future<int?>> open(
      WidgetTester tester, {
      bool reducedMotion = false,
      bool barrierDismissible = true,
    }) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: reducedMotion),
            child: child!,
          ),
          home: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      final result = showAppDialog<int>(
        context,
        barrierDismissible: barrierDismissible,
        builder: (dialogContext) => AppDialog(
          title: 'Tạm dừng',
          content: const Text('Ván đang dừng.'),
          actions: [
            AppButton.primary(
              label: 'Tiếp tục',
              onPressed: () => Navigator.pop(dialogContext, 1),
            ),
            AppButton.secondary(label: 'Thoát', onPressed: () {}),
          ],
        ),
      );
      return result;
    }

    testWidgets('opens over the page behind the scrim, 360 wide at most', (
      tester,
    ) async {
      await open(tester);
      await tester.pumpAndSettle();

      expect(find.text('Tạm dừng'), findsOneWidget);
      expect(
        tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color,
        AppColors.scrim,
      );
      final card = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(AppDialog),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = card.decoration as BoxDecoration;
      expect(decoration.color, AppColors.surface);
      expect(decoration.boxShadow, [AppShadow.md]);
      expect(
        tester
            .getSize(
              find
                  .descendant(
                    of: find.byType(AppDialog),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .width,
        AppSize.dialogMaxWidth,
      );
      expect(
        tester.getSize(find.byType(AppButton).first).width,
        AppSize.dialogMaxWidth - 2 * AppSpace.s6,
      );
    });

    testWidgets('a button closes it with a result', (tester) async {
      final result = await open(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();

      expect(await result, 1);
      expect(find.byType(AppDialog), findsNothing);
    });

    testWidgets('a tap behind it closes it, unless it cannot be dismissed', (
      tester,
    ) async {
      var result = await open(tester);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(await result, isNull);
      expect(find.byType(AppDialog), findsNothing);

      result = await open(tester, barrierDismissible: false);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(find.byType(AppDialog), findsOneWidget);
    });

    testWidgets('appears in motion.base, or at once when motion is reduced', (
      tester,
    ) async {
      await open(tester);
      await tester.pump();
      await tester.pump(AppMotion.base ~/ 2);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(AppMotion.base);
      expect(tester.hasRunningAnimations, isFalse);

      await tester.pumpWidget(const SizedBox());
      await open(tester, reducedMotion: true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('Tạm dừng'), findsOneWidget);
    });
  });
}
