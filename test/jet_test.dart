import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/jet.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/game/tilt.dart' show Xy;

void main() {
  // The spec's starting values, pinned here so that tuning the defaults does
  // not move these expectations.
  final params = PhysicsParams()
    ..tankHeight = 16
    ..pulsePeakAcceleration = 100
    ..pulseDuration = 0.35
    ..forceZoneMouthWidth = 1.6
    ..forceZoneHalfAngleDegrees = 20
    ..forceZoneRange = 12;

  double leftJet(
    double x,
    double y, {
    double elapsed = 0,
    double strength = 1,
  }) => jetAcceleration(
    x: x,
    y: y,
    jetX: 2,
    elapsed: elapsed,
    strength: strength,
    params: params,
  );

  group('force zone (spec criterion 1)', () {
    test('a rim on the jet mouth is pushed', () {
      expect(leftJet(2, 16), greaterThan(0));
      expect(leftJet(1.3, 16), greaterThan(0));
      expect(leftJet(2.7, 16), greaterThan(0));
    });

    test('a rim on the floor beside the mouth gets no force', () {
      expect(leftJet(1.1, 16), 0);
      expect(leftJet(2.9, 16), 0);
    });

    test('the zone widens upward by its half angle', () {
      // 5 units above the jet the half width is 0.8 + 5 * tan(20°) = 2.62.
      expect(leftJet(4.5, 11), greaterThan(0));
      expect(leftJet(4.7, 11), 0);
    });

    test('a rim on the right jet gets no force from the left jet', () {
      expect(leftJet(8, 16), 0);
    });
  });

  group('falloff (spec criterion 2)', () {
    test('is at its peak on the jet at the moment of the press', () {
      expect(leftJet(2, 16), 100);
    });

    test('fades evenly to zero at the end of the range', () {
      expect(leftJet(2, 10), closeTo(50, 1e-9));
      expect(leftJet(2, 4), 0);
      expect(leftJet(2, 3), 0);
    });

    test('fades evenly to zero at the end of the duration', () {
      expect(leftJet(2, 16, elapsed: 0.175), closeTo(50, 1e-9));
      expect(leftJet(2, 16, elapsed: 0.35), 0);
      expect(leftJet(2, 16, elapsed: 1), 0);
    });

    test('scales with the strength of the pulse', () {
      expect(leftJet(2, 16, strength: 0.9), closeTo(90, 1e-9));
    });
  });

  group('pulse (spec criterion 3)', () {
    double atMouth(Pulse pulse) =>
        pulse.accelerationAt(x: 2, y: 16, jetX: 2, params: params);

    test('a jet that was never pumped pushes nothing', () {
      expect(atMouth(Pulse()), 0);
    });

    test('a press starts a pulse that dies after its duration', () {
      final pulse = Pulse()..press(1);
      expect(atMouth(pulse), 100);
      pulse.advance(0.175);
      expect(atMouth(pulse), closeTo(50, 1e-9));
      pulse.advance(0.175);
      expect(atMouth(pulse), 0);
    });

    test('pressing again restarts the pulse instead of stacking', () {
      final pulse = Pulse()..press(1);
      pulse.advance(0.1);
      pulse.press(1);
      expect(atMouth(pulse), 100);
      for (var i = 0; i < 20; i++) {
        pulse.advance(0.01);
        pulse.press(1);
        expect(atMouth(pulse), lessThanOrEqualTo(100));
      }
    });

    test('restarting puts a pulse back at its own peak, from where it fades '
        'as usual', () {
      final pulse = Pulse()..press(0.9);
      pulse.advance(0.2);

      pulse.restart();
      expect(atMouth(pulse), closeTo(90, 1e-9));

      pulse.advance(0.175);
      expect(atMouth(pulse), closeTo(45, 1e-9));
    });
  });

  group('pulse strength', () {
    test('spreads evenly around 1, within the spread', () {
      expect(pulseStrength(0, 0.1), closeTo(0.9, 1e-9));
      expect(pulseStrength(0.5, 0.1), closeTo(1, 1e-9));
      expect(pulseStrength(1, 0.1), closeTo(1.1, 1e-9));
    });

    test('is always 1 without a spread', () {
      expect(pulseStrength(0, 0), 1);
      expect(pulseStrength(0.99, 0), 1);
    });
  });

  group('push direction', () {
    tearDown(() => params.fanJets = false);

    Xy direction(double x, double y, {required bool fan}) =>
        jetDirection(x: x, y: y, jetX: 2, params: params..fanJets = fan);

    test('a jet pushes straight up unless its force fans out', () {
      for (final (x, y) in [(2.0, 16.0), (2.8, 16.0), (4.5, 11.0)]) {
        expect(direction(x, y, fan: false), (x: 0, y: -1));
      }
    });

    test('a fanned jet pushes straight up on its axis', () {
      final (:x, :y) = direction(2, 12, fan: true);

      expect(x, 0);
      expect(y, -1);
    });

    test('a fanned jet pushes along the edge of the force zone there, at its '
        'half angle away from the jet', () {
      // sin 20° and cos 20°. The half width 5 units up is 2.6199.
      for (final (dx, y) in [(0.8, 16.0), (2.6199, 11.0)]) {
        final right = direction(2 + dx, y, fan: true);
        expect(right.x, closeTo(0.34202, 1e-4));
        expect(right.y, closeTo(-0.93969, 1e-4));

        final left = direction(2 - dx, y, fan: true);
        expect(left.x, closeTo(-0.34202, 1e-4));
        expect(left.y, closeTo(-0.93969, 1e-4));
      }
    });

    test('a fanned jet leans less the nearer to its axis', () {
      // Halfway to the edge of the mouth: atan(tan 20° / 2) = 10.314°.
      final (:x, :y) = direction(2.4, 16, fan: true);

      expect(x, closeTo(0.17904, 1e-4));
      expect(y, closeTo(-0.98384, 1e-4));
    });

    test('a fanned jet whose zone does not widen pushes straight up', () {
      final straight = PhysicsParams()
        ..fanJets = true
        ..forceZoneHalfAngleDegrees = 0;

      expect(jetDirection(x: 2.5, y: 14, jetX: 2, params: straight), (
        x: 0,
        y: -1,
      ));
    });
  });

  group('push of a pulse', () {
    tearDown(() => params.fanJets = false);

    test('is as strong as the pulse there, along the direction of the jet', () {
      final pulse = Pulse()..press(1);
      // The mouth edge at the moment of the press: 100 at 20° from upright.
      params.fanJets = true;
      final fanned = pulse.pushAt(x: 2.8, y: 16, jetX: 2, params: params);
      expect(fanned.x, closeTo(34.202, 1e-2));
      expect(fanned.y, closeTo(-93.969, 1e-2));

      params.fanJets = false;
      expect(pulse.pushAt(x: 2.8, y: 16, jetX: 2, params: params), (
        x: 0,
        y: -100,
      ));
    });

    test('is nothing outside the force zone', () {
      final pulse = Pulse()..press(1);

      expect(pulse.pushAt(x: 2.9, y: 16, jetX: 2, params: params), (
        x: 0,
        y: 0,
      ));
    });
  });
}
