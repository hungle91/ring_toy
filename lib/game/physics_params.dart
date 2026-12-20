/// Every physics and layout number of the game. Lengths are tank units, the
/// origin is the tank's top-left corner and y points down.
class PhysicsParams {
  double tankWidth = 10;
  double tankHeight = 16;
  double wallThickness = 1;

  // A longer frame is simulated as this much time, so a stalled frame cannot
  // carry a ring through a peg.
  double maxTimeStep = 1 / 30;

  double gravity = 8;
  double linearDamping = 1.5;
  double angularDamping = 2;
  double restitution = 0.2;
  double friction = 0.3;

  double rimDistance = 1;
  double rimRadius = 0.12;
  double ringDensity = 1;

  double pulsePeakAcceleration = 100;
  double pulseDuration = 0.35;
  double pulseStrengthSpread = 0.1;
  double forceZoneMouthWidth = 1.6;
  double forceZoneHalfAngleDegrees = 20;
  double forceZoneRange = 12;

  List<double> jetXs = [2, 8];

  // First-slice layout: one ring resting on the left jet, one with a single
  // rim in its force zone, one dropped from the top.
  List<({double x, double y})> ringSpawns = [
    (x: 1.85, y: 15.88),
    (x: 3.15, y: 15.88),
    (x: 6, y: 1),
  ];
}
