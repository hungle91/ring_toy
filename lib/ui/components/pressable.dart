import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// What the buttons and the switch share: it tells [builder] whether a finger
/// is down, and while [onPressed] is null it dims the control and ignores taps.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.label,
    this.toggled,
  });

  final VoidCallback? onPressed;
  final Widget Function(BuildContext context, bool pressed) builder;

  /// What a screen reader says; a control with text of its own can leave it out.
  final String? label;

  /// Set for a switch: a screen reader then says it is on or off, not a button.
  final bool? toggled;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  var _down = false;

  void _setDown(bool down) => setState(() => _down = down);

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      button: widget.toggled == null,
      toggled: widget.toggled,
      enabled: enabled,
      label: widget.label,
      child: Opacity(
        opacity: enabled ? 1 : AppOpacity.disabled,
        // The control sinks as the finger lands, not after the tap is known.
        child: Listener(
          onPointerDown: (_) => _setDown(true),
          onPointerUp: (_) => _setDown(false),
          onPointerCancel: (_) => _setDown(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            child: widget.builder(context, enabled && _down),
          ),
        ),
      ),
    );
  }
}
