import 'tilt.dart';

/// Whether a ring is on a peg: the segment between its two rim centers
/// [rimA] and [rimB] meets the peg axis, from [pegFoot] to [pegTop]. Touching
/// an end counts as meeting.
bool isOnPeg(Xy rimA, Xy rimB, Xy pegFoot, Xy pegTop) {
  final footSide = _side(rimA, rimB, pegFoot);
  final topSide = _side(rimA, rimB, pegTop);
  final rimASide = _side(pegFoot, pegTop, rimA);
  final rimBSide = _side(pegFoot, pegTop, rimB);
  if (footSide * topSide < 0 && rimASide * rimBSide < 0) return true;
  return (footSide == 0 && _within(rimA, rimB, pegFoot)) ||
      (topSide == 0 && _within(rimA, rimB, pegTop)) ||
      (rimASide == 0 && _within(pegFoot, pegTop, rimA)) ||
      (rimBSide == 0 && _within(pegFoot, pegTop, rimB));
}

/// Which side of the line from [from] to [to] the point [p] is on: the sign
/// of the cross product, zero on the line.
double _side(Xy from, Xy to, Xy p) =>
    (to.x - from.x) * (p.y - from.y) - (to.y - from.y) * (p.x - from.x);

/// Whether [p], on the line through [from] and [to], lies between them.
bool _within(Xy from, Xy to, Xy p) =>
    p.x >= (from.x < to.x ? from.x : to.x) &&
    p.x <= (from.x < to.x ? to.x : from.x) &&
    p.y >= (from.y < to.y ? from.y : to.y) &&
    p.y <= (from.y < to.y ? to.y : from.y);
