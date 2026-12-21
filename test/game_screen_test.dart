import 'dart:async';
import 'dart:math';

import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/game/ring_toy_game.dart';
import 'package:ring_toy/game/tilt.dart';
import 'package:ring_toy/services/screen_awake.dart';
import 'package:ring_toy/ui/game_screen.dart';
import 'package:ring_toy/ui/tokens.dart';
import 'package:ring_toy/ui/tuning_panel.dart';

import 'game_loading.dart';

const frame = Duration(milliseconds: 16);

class FakeScreenAwake implements ScreenAwake {
  var kept = false;

  @override
  Future<void> keep(bool awake) async => kept = awake;
}

Future<RingToyGame> pumpScreen(WidgetTester tester, GameScreen screen) async {
  await tester.pumpWidget(MaterialApp(home: screen));
  final game = tester
      .widget<GameWidget<RingToyGame>>(find.byType(GameWidget<RingToyGame>))
      .game!;
  await pumpUntilLoaded(tester, game);
  return game;
}

void main() {
  testWidgets('without a tank overlay there is no tuning button', (
    tester,
  ) async {
    await pumpScreen(tester, GameScreen(params: PhysicsParams()));

    expect(find.text('Chỉnh'), findsNothing);
    expect(find.bySemanticsLabel('Bơm trái'), findsOneWidget);
    expect(find.bySemanticsLabel('Bơm phải'), findsOneWidget);
  });

  testWidgets('the HUD shows the counted rings, read out as a sentence', (
    tester,
  ) async {
    final game = await pumpScreen(tester, GameScreen(params: PhysicsParams()));

    expect(find.text('0/10'), findsOneWidget);
    expect(find.bySemanticsLabel('0 trên 10 vòng'), findsOneWidget);

    game.countedRings.value = 7;
    await tester.pump();

    expect(find.text('7/10'), findsOneWidget);
    expect(find.bySemanticsLabel('7 trên 10 vòng'), findsOneWidget);
  });

  testWidgets('the HUD clock stays at 0:00,0 until the first pump, then runs, '
      'read out in whole seconds', (tester) async {
    await pumpScreen(tester, GameScreen(params: PhysicsParams()));
    for (var i = 0; i < 60; i++) {
      await tester.pump(frame);
    }
    expect(find.text('0:00,0'), findsOneWidget);
    expect(find.bySemanticsLabel('0 phút 0 giây'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Bơm trái'));
    // 1.28 s.
    for (var i = 0; i < 80; i++) {
      await tester.pump(frame);
    }

    expect(find.text('0:01,2'), findsOneWidget);
    expect(find.bySemanticsLabel('0 phút 1 giây'), findsOneWidget);
  });

  testWidgets('the hint shows while the round is ready, fades at the first '
      'pump and comes back with Chơi lại', (tester) async {
    const hint = 'Bấm để bơm · Nghiêng để vòng trôi';
    final accelerometer = StreamController<Xy>.broadcast();
    addTearDown(accelerometer.close);
    await pumpScreen(
      tester,
      GameScreen(params: PhysicsParams(), accelerometer: accelerometer.stream),
    );
    expect(find.semantics.byLabel(hint), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Bơm trái'));
    await tester.pump(frame);
    // Still fading.
    expect(find.semantics.byLabel(hint), findsOneWidget);
    await tester.pump(AppMotion.base);
    expect(find.semantics.byLabel(hint), findsNothing);

    await tester.tap(find.text('Chơi lại'));
    await tester.pump();
    expect(find.semantics.byLabel(hint), findsOneWidget);
  });

  testWidgets('the hint only says Bấm để bơm while the tilt is off', (
    tester,
  ) async {
    const hint = 'Bấm để bơm';
    final accelerometer = StreamController<Xy>.broadcast();
    addTearDown(accelerometer.close);

    await pumpScreen(tester, GameScreen(params: PhysicsParams()));
    expect(find.semantics.byLabel(hint), findsOneWidget);

    await pumpScreen(
      tester,
      GameScreen(
        key: UniqueKey(),
        params: PhysicsParams()..tiltEnabled = false,
        accelerometer: accelerometer.stream,
      ),
    );
    expect(find.semantics.byLabel(hint), findsOneWidget);

    await pumpScreen(
      tester,
      GameScreen(
        key: UniqueKey(),
        params: PhysicsParams(),
        accelerometer: accelerometer.stream,
      ),
    );
    accelerometer.addError(Exception('NO_SENSOR'));
    await tester.pump();
    expect(find.semantics.byLabel(hint), findsOneWidget);
  });

  testWidgets('the open tuning panel leaves the pump and reset buttons in '
      'reach', (tester) async {
    final params = PhysicsParams();
    await pumpScreen(
      tester,
      GameScreen(
        params: params,
        tankOverlayBuilder: (onParamsChanged) =>
            TuningPanel(params: params, onChanged: onParamsChanged),
      ),
    );

    await tester.tap(find.text('Chỉnh'));
    await tester.pump();

    expect(find.byType(Slider), findsWidgets);
    expect(find.bySemanticsLabel('Bơm trái').hitTestable(), findsOneWidget);
    expect(find.bySemanticsLabel('Bơm phải').hitTestable(), findsOneWidget);
    expect(find.text('Chơi lại').hitTestable(), findsOneWidget);
  });

  testWidgets('the position sliders of the tuning panel move a jet and a peg '
      'in the tank', (tester) async {
    final params = PhysicsParams()..ringCount = 1;
    final game = await pumpScreen(
      tester,
      GameScreen(
        params: params,
        tankOverlayBuilder: (onParamsChanged) =>
            TuningPanel(params: params, onChanged: onParamsChanged),
      ),
    );
    final ring = game.rings.single;
    final middle = params.tankWidth / 2;
    // Between the pegs, out of reach of both jets.
    ring.moveTo(Vector2(middle, params.lyingRingY));
    await tester.tap(find.text('Chỉnh'));
    await tester.pump();

    Future<void> slideToTheMiddle(String name) async {
      final slider = find.descendant(
        of: find.byKey(ValueKey(name)),
        matching: find.byType(Slider),
      );
      await tester.ensureVisible(slider);
      await tester.pump();
      await tester.tap(slider);
      await tester.pump();
    }

    await slideToTheMiddle('jetXs[0]');
    final gesture = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel('Bơm trái')),
    );
    for (var i = 0; i < 30; i++) {
      await tester.pump(frame);
    }
    await gesture.up();
    expect(params.lyingRingY - ring.body.position.y, greaterThan(1));

    await slideToTheMiddle('pegXs[0]');
    expect(game.pegs[0].body.position.x, closeTo(middle, 0.1));
  });

  testWidgets('holding Bơm trái in hold-to-spray mode lifts the ring until '
      'the button is let go', (tester) async {
    final params = PhysicsParams()
      ..floorSlopeDegrees = 0
      ..floorFriction = 0.3
      ..holdToSpray = true
      ..ringCount = 1;
    final game = await pumpScreen(tester, GameScreen(params: params));
    final ring = game.rings.single;
    ring.moveTo(Vector2(params.jetXs[0], params.lyingRingY));
    final restingY = ring.body.position.y;

    final gesture = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel('Bơm trái')),
    );
    for (var i = 0; i < 60; i++) {
      await tester.pump(frame);
    }
    // One pulse lifts the ring 5 to 6 units.
    expect(restingY - ring.body.position.y, greaterThan(10));

    await gesture.up();
    for (var i = 0; i < 600; i++) {
      await tester.pump(frame);
    }
    expect(ring.body.position.y, closeTo(restingY, 0.05));
  });

  testWidgets('Chơi lại scatters the rings again and sets the clock back to '
      'zero until the next first pump', (tester) async {
    final game = await pumpScreen(tester, GameScreen(params: PhysicsParams()));
    List<double> xs() => [for (final ring in game.rings) ring.body.position.x];
    await tester.tap(find.bySemanticsLabel('Bơm trái'));
    for (var i = 0; i < 30; i++) {
      await tester.pump(frame);
    }
    final before = xs();

    await tester.tap(find.text('Chơi lại'));
    for (var i = 0; i < 30; i++) {
      await tester.pump(frame);
    }

    expect(xs(), isNot(before));
    expect(find.text('0:00,0'), findsOneWidget);
  });

  testWidgets('both pump buttons can be pressed at the same time', (
    tester,
  ) async {
    final params = PhysicsParams()..ringCount = 2;
    final game = await pumpScreen(tester, GameScreen(params: params));
    for (final (index, ring) in game.rings.indexed) {
      ring.moveTo(Vector2(params.jetXs[index], params.lyingRingY));
    }

    final left = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel('Bơm trái')),
      pointer: 1,
    );
    final right = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel('Bơm phải')),
      pointer: 2,
    );
    for (var i = 0; i < 30; i++) {
      await tester.pump(frame);
    }
    await left.up();
    await right.up();

    for (final ring in game.rings) {
      expect(params.lyingRingY - ring.body.position.y, greaterThan(1));
    }
  });

  testWidgets('each pump button is a button at least as big as the pump '
      'touch target, named for the screen reader', (tester) async {
    await pumpScreen(tester, GameScreen(params: PhysicsParams()));

    for (final label in ['Bơm trái', 'Bơm phải']) {
      final button = find.bySemanticsLabel(label);
      final size = tester.getSize(button);
      expect(size.width, greaterThanOrEqualTo(AppTouch.pump));
      expect(size.height, greaterThanOrEqualTo(AppTouch.pump));
      expect(
        tester.getSemantics(button),
        isSemantics(label: label, isButton: true, hasTapAction: true),
      );
      expect(find.text(label), findsNothing);
    }
  });

  testWidgets('a tap from the screen reader on Bơm trái gives one pulse, even '
      'in hold-to-spray mode', (tester) async {
    final params = PhysicsParams()
      ..floorSlopeDegrees = 0
      ..floorFriction = 0.3
      ..holdToSpray = true
      ..ringCount = 1;
    final game = await pumpScreen(tester, GameScreen(params: params));
    final ring = game.rings.single;
    ring.moveTo(Vector2(params.jetXs[0], params.lyingRingY));
    final restingY = ring.body.position.y;

    tester.semantics.tap(find.semantics.byLabel('Bơm trái'));
    var highestY = restingY;
    for (var i = 0; i < 60; i++) {
      await tester.pump(frame);
      highestY = min(highestY, ring.body.position.y);
    }

    // One pulse lifts the ring 5 to 6 units; spraying on lifts it further.
    expect(restingY - highestY, inInclusiveRange(1, 8));
  });

  testWidgets('Bơm trái stays down in hold-to-spray mode until the last of '
      'two fingers on it lifts', (tester) async {
    final params = PhysicsParams()
      ..floorSlopeDegrees = 0
      ..floorFriction = 0.3
      ..holdToSpray = true
      ..ringCount = 1;
    final game = await pumpScreen(tester, GameScreen(params: params));
    final ring = game.rings.single;
    ring.moveTo(Vector2(params.jetXs[0], params.lyingRingY));
    final restingY = ring.body.position.y;
    final button = tester.getCenter(find.bySemanticsLabel('Bơm trái'));

    final first = await tester.startGesture(button, pointer: 1);
    final second = await tester.startGesture(button, pointer: 2);
    await first.up();
    for (var i = 0; i < 60; i++) {
      await tester.pump(frame);
    }
    expect(restingY - ring.body.position.y, greaterThan(10));

    await second.up();
    for (var i = 0; i < 600; i++) {
      await tester.pump(frame);
    }
    expect(ring.body.position.y, closeTo(restingY, 0.05));
  });

  // The app passes through every state on its way to the background and
  // back.
  const toBackground = [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  const toForeground = [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ];

  Future<void> pass(WidgetTester tester, List<AppLifecycleState> states) {
    states.forEach(tester.binding.handleAppLifecycleStateChanged);
    return tester.pump();
  }

  testWidgets('keeps the screen awake while the play screen is open', (
    tester,
  ) async {
    final screenAwake = FakeScreenAwake();
    await pumpScreen(
      tester,
      GameScreen(params: PhysicsParams(), screenAwake: screenAwake),
    );
    expect(screenAwake.kept, isTrue);

    await tester.pumpWidget(const SizedBox());

    expect(screenAwake.kept, isFalse);
  });

  testWidgets('the rings stand still while the app is in the background and '
      'do not jump when it comes back', (tester) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    await pass(tester, [AppLifecycleState.resumed]);
    final params = PhysicsParams()..ringCount = 1;
    final game = await pumpScreen(tester, GameScreen(params: params));
    final ring = game.rings.single;
    ring.moveTo(Vector2(params.jetXs[0], params.lyingRingY));
    final gesture = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel('Bơm trái')),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(frame);
    }
    await gesture.up();
    final before = ring.body.position.clone();
    expect(params.lyingRingY - before.y, greaterThan(0.1));

    await pass(tester, toBackground);
    await tester.pump(const Duration(seconds: 10));
    expect(ring.body.position, before);

    await pass(tester, toForeground);
    await tester.pump(frame);
    expect((ring.body.position - before).length, lessThan(0.5));
  });

  group('the accelerometer', () {
    late StreamController<Xy> accelerometer;
    setUp(() => accelerometer = StreamController.broadcast());
    tearDown(() => accelerometer.close());

    // The tilt sets the gravity only once the round is played.
    Future<void> startRound(WidgetTester tester) =>
        tester.tap(find.bySemanticsLabel('Bơm trái'));

    testWidgets('tilts the gravity in the tank once the round is played', (
      tester,
    ) async {
      final game = await pumpScreen(
        tester,
        GameScreen(
          params: PhysicsParams(),
          accelerometer: accelerometer.stream,
        ),
      );
      accelerometer.add((x: 9.80665, y: 0));
      await tester.pump(frame);
      expect(game.world.gravity, Vector2(0, game.params.gravity));

      await startRound(tester);
      await tester.pump(frame);
      await tester.pump(frame);

      expect(game.world.gravity.x, closeTo(-8, 0.01));
      expect(game.world.gravity.y, closeTo(0, 0.01));
    });

    testWidgets('is let go while the app is in the background and listened '
        'to again when the app comes back', (tester) async {
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      await pass(tester, [AppLifecycleState.resumed]);
      final params = PhysicsParams();
      final game = await pumpScreen(
        tester,
        GameScreen(params: params, accelerometer: accelerometer.stream),
      );
      await startRound(tester);
      accelerometer.add((x: 9.80665, y: 0));
      await tester.pump(frame);
      await tester.pump(frame);
      expect(accelerometer.hasListener, isTrue);
      expect(game.world.gravity.x, lessThan(0));

      await pass(tester, toBackground);
      expect(accelerometer.hasListener, isFalse);

      await pass(tester, toForeground);
      expect(accelerometer.hasListener, isTrue);
      // The reading from before the pause is forgotten.
      await tester.pump(frame);
      expect(game.world.gravity, Vector2(0, params.gravity));
    });

    testWidgets('is let go when the screen closes', (tester) async {
      await pumpScreen(
        tester,
        GameScreen(
          params: PhysicsParams(),
          accelerometer: accelerometer.stream,
        ),
      );
      expect(accelerometer.hasListener, isTrue);

      await tester.pumpWidget(const SizedBox());

      expect(accelerometer.hasListener, isFalse);
    });

    testWidgets('is listened to only while the tilt switch of the tuning '
        'panel is on', (tester) async {
      final params = PhysicsParams()..tiltEnabled = false;
      final game = await pumpScreen(
        tester,
        GameScreen(
          params: params,
          accelerometer: accelerometer.stream,
          tankOverlayBuilder: (onParamsChanged) =>
              TuningPanel(params: params, onChanged: onParamsChanged),
        ),
      );
      expect(accelerometer.hasListener, isFalse);
      await tester.tap(find.text('Chỉnh'));
      await tester.pump();
      final tiltSwitch = find.widgetWithText(SwitchListTile, 'tiltEnabled');
      await tester.ensureVisible(tiltSwitch);
      await tester.pump();

      await tester.tap(tiltSwitch);
      await tester.pump();
      expect(accelerometer.hasListener, isTrue);

      await startRound(tester);
      accelerometer.add((x: 9.80665, y: 0));
      await tester.pump(frame);
      expect(game.world.gravity.x, lessThan(0));
      await tester.tap(tiltSwitch);
      await tester.pump(frame);
      expect(accelerometer.hasListener, isFalse);
      expect(game.world.gravity, Vector2(0, params.gravity));
    });

    testWidgets('of a phone that has none leaves the gravity pointing to the '
        'tank floor', (tester) async {
      final params = PhysicsParams();
      final game = await pumpScreen(
        tester,
        GameScreen(params: params, accelerometer: accelerometer.stream),
      );

      accelerometer.addError(Exception('NO_SENSOR'));
      await tester.pump(frame);

      expect(tester.takeException(), isNull);
      expect(accelerometer.hasListener, isFalse);
      expect(game.world.gravity, Vector2(0, params.gravity));

      await pass(tester, [AppLifecycleState.resumed]);
      await pass(tester, toBackground);
      await pass(tester, toForeground);
      expect(accelerometer.hasListener, isFalse);
    });
  });
}
