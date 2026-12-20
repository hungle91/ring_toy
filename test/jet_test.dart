import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/jet.dart';
import 'package:ring_toy/game/physics_params.dart';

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
}
