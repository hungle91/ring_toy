import 'package:flutter_test/flutter_test.dart';
import 'package:ring_toy/game/floor.dart';
import 'package:ring_toy/game/physics_params.dart';

void main() {
  test('a floor slope of zero is a flat floor', () {
    final params = PhysicsParams()..floorSlopeDegrees = 0;

    for (final x in [0.0, 2.0, 3.7, 5.0, 10.0]) {
      expect(floorHeight(x, params), 0, reason: 'x = $x');
    }
    expect(highestFloor(0, 10, params), 0);
  });

  test('a sloped floor is lowest at each jet and rises by the slope with the '
      'distance to the nearest jet', () {
    // Jets at 2 and 8; tan 10° = 0.17633.
    final params = PhysicsParams()..floorSlopeDegrees = 10;

    expect(floorHeight(2, params), 0);
    expect(floorHeight(8, params), 0);
    expect(floorHeight(0, params), closeTo(0.35265, 1e-5));
    expect(floorHeight(4, params), closeTo(0.35265, 1e-5));
    expect(floorHeight(5, params), closeTo(0.52898, 1e-5));
    expect(floorHeight(6, params), closeTo(0.35265, 1e-5));
    expect(floorHeight(10, params), closeTo(0.35265, 1e-5));
  });

  test('the floor follows a jet that its slider moved', () {
    final params = PhysicsParams()
      ..floorSlopeDegrees = 10
      ..jetXs = [8, 1];

    expect(floorHeight(1, params), 0);
    expect(floorHeight(4.5, params), closeTo(0.61714, 1e-5));
  });

  test('the floor changes slope at the walls, at each jet and halfway '
      'between two jets', () {
    final params = PhysicsParams()..floorSlopeDegrees = 10;

    expect(floorCornerXs(params), [0, 2, 5, 8, 10]);
    expect(floorCornerXs(params..jetXs = [8, 1]), [0, 1, 4.5, 8, 10]);
    expect(floorCornerXs(params..jetXs = [0, 10]), [0, 5, 10]);
  });

  test('the highest floor under a stretch is at one of its ends or at a ridge '
      'inside it', () {
    final params = PhysicsParams()..floorSlopeDegrees = 10;

    expect(highestFloor(2.5, 3.5, params), closeTo(0.26449, 1e-5));
    expect(highestFloor(0.2, 1.2, params), closeTo(0.31739, 1e-5));
    expect(highestFloor(4.4, 5.8, params), closeTo(0.52898, 1e-5));
  });

  test('a ring lying flat on a flat floor is one rim radius above it', () {
    final params = PhysicsParams()..floorSlopeDegrees = 0;

    expect(lowestLyingRingY(5, params), 15.8);
    expect(lowestLyingRingY(5, params), params.lyingRingY);
  });

  test('a ring lying flat is clear of the highest floor under it, by the '
      'height of a rim that touches the slope', () {
    // 16 - floor - 0.2 / cos 10°, which is 0.20309.
    final params = PhysicsParams()..floorSlopeDegrees = 10;

    // Over the ridge at 5: floor 0.52898.
    expect(lowestLyingRingY(5, params), closeTo(15.26793, 1e-5));
    // Over the jet at 2, the floor is highest under the ends: 0.12343.
    expect(lowestLyingRingY(2, params), closeTo(15.67348, 1e-5));
    // Against the left wall: floor 0.35265 at the wall.
    expect(lowestLyingRingY(0.7, params), closeTo(15.44426, 1e-5));
  });
}
