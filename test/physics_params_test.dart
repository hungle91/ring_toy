import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/physics_params.dart';

void main() {
  test('the spec parameters of the first slices are all tunable', () {
    expect(
      PhysicsParams().tunables.map((tunable) => tunable.name),
      containsAll([
        'gravity',
        'linearDamping',
        'angularDamping',
        'restitution',
        'friction',
        'pulsePeakAcceleration',
        'pulseDuration',
        'forceZoneMouthWidth',
        'forceZoneHalfAngleDegrees',
        'forceZoneRange',
        'pulseStrengthSpread',
      ]),
    );
  });

  test('every default lies inside the range of its slider', () {
    for (final tunable in PhysicsParams().tunables) {
      expect(
        tunable.read(),
        inInclusiveRange(tunable.min, tunable.max),
        reason: tunable.name,
      );
    }
  });

  test('each tunable reads and writes its own parameter and no other', () {
    final params = PhysicsParams();
    for (final tunable in params.tunables) {
      final others = params.tunables.where((other) => other != tunable);
      final before = {for (final other in others) other.name: other.read()};
      final value = (tunable.read() + tunable.max) / 2;

      tunable.write(value);

      expect(tunable.read(), value, reason: tunable.name);
      for (final other in others) {
        expect(other.read(), before[other.name], reason: tunable.name);
      }
    }
  });

  test('a tunable changes the field that the game reads', () {
    final params = PhysicsParams();
    params.tunables.firstWhere((t) => t.name == 'gravity').write(12.5);
    params.toggles.firstWhere((t) => t.name == 'holdToSpray').write(true);

    expect(params.gravity, 12.5);
    expect(params.holdToSpray, isTrue);
  });

  test('tunedValues holds the current value of every tunable and toggle', () {
    final params = PhysicsParams()
      ..gravity = 12.5
      ..holdToSpray = true;

    final json = jsonDecode(jsonEncode(params.tunedValues())) as Map;

    expect(json.keys, [
      ...params.tunables.map((tunable) => tunable.name),
      'holdToSpray',
    ]);
    expect(json['gravity'], 12.5);
    expect(json['pulseDuration'], 0.35);
    expect(json['holdToSpray'], isTrue);
  });
}
