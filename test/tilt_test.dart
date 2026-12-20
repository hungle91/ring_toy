import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/physics_params.dart';
import 'package:ring_toy/game/tilt.dart';

void main() {
  final params = PhysicsParams()..gravity = 8;

  void expectGravity(Xy reading, double x, double y) {
    final gravity = tankGravity(reading, params);
    expect(gravity.x, closeTo(x, 1e-9));
    expect(gravity.y, closeTo(y, 1e-9));
  }

  test('a phone held upright pulls straight down to the tank floor', () {
    expectGravity((x: 0, y: 9.80665), 0, 8);
  });

  test('a phone lying flat pulls nowhere', () {
    expectGravity((x: 0, y: 0), 0, 0);
  });

  test('a phone held upside down pulls up to the top of the tank', () {
    expectGravity((x: 0, y: -9.80665), 0, -8);
  });

  test('a phone on its left edge pulls to the left wall', () {
    expectGravity((x: 9.80665, y: 0), -8, 0);
  });

  test('a shaken phone pulls no harder than gravity', () {
    expectGravity((x: 0, y: 30), 0, 8);
    expectGravity((x: -30, y: 40), 4.8, 6.4);
  });

  test('the first reading passes the filter unchanged', () {
    expect(filterTilt(null, (x: 3, y: 4), 1 / 60, params), (x: 3.0, y: 4.0));
  });

  test('after one time constant the filter has covered 63% of a step', () {
    final params = PhysicsParams()..tiltFilterTimeConstant = 0.2;
    var filtered = (x: 0.0, y: 0.0);
    for (var frame = 0; frame < 12; frame++) {
      filtered = filterTilt(filtered, (x: 10, y: -10), 1 / 60, params);
    }
    expect(filtered.x, closeTo(6.32, 0.01));
    expect(filtered.y, closeTo(-6.32, 0.01));
  });

  test('a time constant of zero turns the filter off', () {
    final params = PhysicsParams()..tiltFilterTimeConstant = 0;
    expect(filterTilt((x: 0, y: 0), (x: 3, y: 4), 1 / 60, params), (
      x: 3.0,
      y: 4.0,
    ));
  });
}
