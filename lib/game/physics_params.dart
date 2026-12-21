/// A number that the tuning panel can change, between [min] and [max].
class Tunable {
  const Tunable(this.name, this.min, this.max, this.read, this.write);

  final String name;
  final double min;
  final double max;
  final double Function() read;
  final void Function(double value) write;
}

/// A switch that the tuning panel can flip.
class Toggle {
  const Toggle(this.name, this.read, this.write);

  final String name;
  final bool Function() read;
  final void Function(bool value) write;
}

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
  // Zero, so that friction cannot hold a rim on the top of a peg.
  double pegFriction = 0;

  // The floor is a V at every jet, so that a ring slides into a force zone.
  // Zero is a flat floor. The friction of the floor decides how steep a
  // slope a ring at rest starts to slide on.
  double floorSlopeDegrees = 0;
  double floorFriction = 0.3;

  int ringCount = 10;
  double rimDistance = 1;
  // With these two sizes a ring on a peg has less sideways play than a rim is
  // wide, so the rings on a peg stack instead of lying side by side.
  double rimRadius = 0.2;
  double pegThickness = 0.3;
  double pegHeight = 3;
  double ringDensity = 1;

  double pulsePeakAcceleration = 100;
  double pulseDuration = 0.35;
  double pulseStrengthSpread = 0.1;
  double forceZoneMouthWidth = 1.6;
  double forceZoneHalfAngleDegrees = 20;
  double forceZoneRange = 12;

  // While a pump button is held, its jet keeps spraying at full force. Off
  // means one pulse per press.
  bool holdToSpray = false;

  // A jet pushes along the lines of its cone, away from itself, instead of
  // straight up.
  bool fanJets = false;

  // A third jet between the pegs, pumped by pressing every pump button
  // together: for a ring in the gap between the pegs, out of reach of the
  // jets of jetXs. One button alone leaves it off, so that ordinary pumping
  // does not blow the rings off the pegs.
  bool middleJet = false;
  // The push of the middle jet, as a share of the push of the other jets.
  double middleJetStrength = 1;
  // Pump buttons pressed within this many seconds count as pressed together.
  // Longer apart is ordinary pumping with a thumb still down.
  double pressedTogetherWindow = 0.15;

  // Off means the gravity points to the tank floor however the phone is held.
  bool tiltEnabled = true;
  double tiltFilterTimeConstant = 0.1;

  // How long a ring stays on a peg before it is counted, in seconds.
  double pegConfirmTime = 0.3;

  // A rim that hits a peg or the tank faster than tachMinSpeed, in units/s,
  // makes a tach, louder up to tachFullSpeed. Two tachs are at least
  // tachMinGap seconds apart, so that many hits at once do not make a noise.
  double tachMinSpeed = 1;
  double tachFullSpeed = 6;
  double tachMinGap = 0.06;

  // The physics world reports no hit slower than this, so it is the lowest
  // tachMinSpeed. Box2D reads it only when the world is created.
  final double hitEventThreshold = 0.5;

  List<double> pegXs = [4, 6];
  List<double> jetXs = [2, 8];

  /// The x of the middle jet: halfway between the two pegs.
  double get middleJetX => (pegXs.first + pegXs.last) / 2;

  /// The y of the top of every peg.
  double get pegTopY => tankHeight - pegHeight;

  /// The y of the center of a ring that lies flat on a flat floor.
  double get lyingRingY => tankHeight - rimRadius;

  /// The sliders of the tuning panel, in order. A new tunable number needs
  /// its field above and one line here.
  late final tunables = <Tunable>[
    Tunable('gravity', 0, 30, () => gravity, (v) => gravity = v),
    Tunable(
      'linearDamping',
      0,
      10,
      () => linearDamping,
      (v) => linearDamping = v,
    ),
    Tunable(
      'angularDamping',
      0,
      10,
      () => angularDamping,
      (v) => angularDamping = v,
    ),
    Tunable('restitution', 0, 1, () => restitution, (v) => restitution = v),
    Tunable('friction', 0, 1, () => friction, (v) => friction = v),
    Tunable(
      'floorSlopeDegrees',
      0,
      30,
      () => floorSlopeDegrees,
      (v) => floorSlopeDegrees = v,
    ),
    Tunable(
      'floorFriction',
      0,
      1,
      () => floorFriction,
      (v) => floorFriction = v,
    ),
    Tunable(
      'pulsePeakAcceleration',
      0,
      300,
      () => pulsePeakAcceleration,
      (v) => pulsePeakAcceleration = v,
    ),
    Tunable(
      'pulseDuration',
      0.05,
      1.5,
      () => pulseDuration,
      (v) => pulseDuration = v,
    ),
    Tunable(
      'forceZoneMouthWidth',
      0.2,
      6,
      () => forceZoneMouthWidth,
      (v) => forceZoneMouthWidth = v,
    ),
    Tunable(
      'forceZoneHalfAngleDegrees',
      0,
      60,
      () => forceZoneHalfAngleDegrees,
      (v) => forceZoneHalfAngleDegrees = v,
    ),
    Tunable(
      'forceZoneRange',
      1,
      16,
      () => forceZoneRange,
      (v) => forceZoneRange = v,
    ),
    Tunable(
      'pulseStrengthSpread',
      0,
      0.5,
      () => pulseStrengthSpread,
      (v) => pulseStrengthSpread = v,
    ),
    Tunable(
      'middleJetStrength',
      0,
      2,
      () => middleJetStrength,
      (v) => middleJetStrength = v,
    ),
    Tunable(
      'tiltFilterTimeConstant',
      0,
      0.5,
      () => tiltFilterTimeConstant,
      (v) => tiltFilterTimeConstant = v,
    ),
    Tunable(
      'pegConfirmTime',
      0,
      2,
      () => pegConfirmTime,
      (v) => pegConfirmTime = v,
    ),
    Tunable(
      'tachMinSpeed',
      hitEventThreshold,
      5,
      () => tachMinSpeed,
      (v) => tachMinSpeed = v,
    ),
    Tunable(
      'tachFullSpeed',
      1,
      20,
      () => tachFullSpeed,
      (v) => tachFullSpeed = v,
    ),
    Tunable('tachMinGap', 0, 0.3, () => tachMinGap, (v) => tachMinGap = v),
    for (var index = 0; index < pegXs.length; index++)
      Tunable(
        'pegXs[$index]',
        0,
        tankWidth,
        () => pegXs[index],
        (v) => pegXs[index] = v,
      ),
    for (var index = 0; index < jetXs.length; index++)
      Tunable(
        'jetXs[$index]',
        0,
        tankWidth,
        () => jetXs[index],
        (v) => jetXs[index] = v,
      ),
  ];

  late final toggles = <Toggle>[
    Toggle('holdToSpray', () => holdToSpray, (v) => holdToSpray = v),
    Toggle('fanJets', () => fanJets, (v) => fanJets = v),
    Toggle('middleJet', () => middleJet, (v) => middleJet = v),
    Toggle('tiltEnabled', () => tiltEnabled, (v) => tiltEnabled = v),
  ];

  /// The current value of everything the tuning panel can change, keyed by
  /// field name, with an index for an entry of a list, so it can be copied
  /// back into the defaults above.
  ///
  /// Not called `toJson`: JSON encoding calls that name on any object, which
  /// would keep the two lists above in a build without the tuning panel.
  Map<String, Object> tunedValues() => {
    for (final tunable in tunables) tunable.name: tunable.read(),
    for (final toggle in toggles) toggle.name: toggle.read(),
  };
}
