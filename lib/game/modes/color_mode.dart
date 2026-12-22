import '../ring_group.dart';
import 'classic_mode.dart';

/// Color match: Classic, but each peg takes only the rings of its own group.
/// The pegs keep their groups in every round, so that best times compare.
class ColorMode extends ClassicMode {
  @override
  List<RingGroup> get pegGroups => const [RingGroup.a, RingGroup.b];
}
