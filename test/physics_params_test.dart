import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/physics_params.dart';

// The field that the slider of each spec parameter of the first slices must
// drive.
final specFields = <String, double Function(PhysicsParams)>{
  'gravity': (params) => params.gravity,
  'linearDamping': (params) => params.linearDamping,
  'angularDamping': (params) => params.angularDamping,
  'restitution': (params) => params.restitution,
  'friction': (params) => params.friction,
  'floorSlopeDegrees': (params) => params.floorSlopeDegrees,
  'floorFriction': (params) => params.floorFriction,
  'pulsePeakAcceleration': (params) => params.pulsePeakAcceleration,
  'pulseDuration': (params) => params.pulseDuration,
  'forceZoneMouthWidth': (params) => params.forceZoneMouthWidth,
  'forceZoneHalfAngleDegrees': (params) => params.forceZoneHalfAngleDegrees,
  'forceZoneRange': (params) => params.forceZoneRange,
  'pulseStrengthSpread': (params) => params.pulseStrengthSpread,
  'pegXs[0]': (params) => params.pegXs[0],
  'pegXs[1]': (params) => params.pegXs[1],
  'jetXs[0]': (params) => params.jetXs[0],
  'jetXs[1]': (params) => params.jetXs[1],
  'tachMinSpeed': (params) => params.tachMinSpeed,
  'tachFullSpeed': (params) => params.tachFullSpeed,
  'tachMinGap': (params) => params.tachMinGap,
};

void main() {
  test('every spec parameter of the first slices has a slider that drives its '
      'own field', () {
    final params = PhysicsParams();
    for (final MapEntry(key: name, value: field) in specFields.entries) {
      final tunable = params.tunables.firstWhere((t) => t.name == name);
      final value = (tunable.min + tunable.max) / 2;

      tunable.write(value);

      expect(field(params), value, reason: name);
    }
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

  test('the tachMinSpeed slider goes no lower than the hits the physics '
      'world reports', () {
    final params = PhysicsParams();
    final slider = params.tunables.firstWhere((t) => t.name == 'tachMinSpeed');

    expect(slider.min, params.hitEventThreshold);
  });

  test('the holdToSpray toggle drives its field', () {
    final params = PhysicsParams();
    params.toggles.firstWhere((t) => t.name == 'holdToSpray').write(true);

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
      'fanJets',
      'middleJet',
      'tiltEnabled',
    ]);
    expect(json['gravity'], 12.5);
    expect(json['pulseDuration'], 0.35);
    expect(json['holdToSpray'], isTrue);
  });
}
