import 'dart:math';

import 'physics_params.dart';

/// How far the tank floor stands above the bottom of the tank at [x]. The
/// floor is a V at every jet: it is lowest there and rises by the floor slope
/// with the distance to the nearest jet.
double floorHeight(double x, PhysicsParams params) =>
    tan(params.floorSlopeDegrees * pi / 180) *
    params.jetXs.map((jetX) => (x - jetX).abs()).reduce(min);

/// The x of every place where the floor changes slope, from wall to wall: the
/// walls, the jets and the ridge halfway between two neighbouring jets.
List<double> floorCornerXs(PhysicsParams params) {
  final jets = [...params.jetXs]..sort();
  return {
    0.0,
    for (final (index, jetX) in jets.indexed) ...[
      if (index > 0) (jets[index - 1] + jetX) / 2,
      jetX,
    ],
    params.tankWidth,
  }.toList()..sort();
}

/// The highest that the floor stands between the x [from] and the x [to].
double highestFloor(double from, double to, PhysicsParams params) => [
  from,
  to,
  ...floorCornerXs(params).where((x) => x > from && x < to),
].map((x) => floorHeight(x, params)).reduce(max);

/// The lowest y that the center of a ring lying flat at [x] can have: no
/// lower, so that neither rim is in the floor. On a flat floor this is
/// [PhysicsParams.lyingRingY].
double lowestLyingRingY(double x, PhysicsParams params) {
  final halfWidth = params.rimDistance / 2 + params.rimRadius;
  // A rim that touches a slope has its center further above it than its
  // radius, measured straight up.
  final rimAboveFloor =
      params.rimRadius / cos(params.floorSlopeDegrees * pi / 180);
  return params.tankHeight -
      highestFloor(x - halfWidth, x + halfWidth, params) -
      rimAboveFloor;
}
