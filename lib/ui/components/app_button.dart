import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'pressable.dart';

enum _Kind { primary, secondary }

/// The primary button sits on a wall and sinks into it when pressed; the
/// secondary one is an outline filled with the surface color, so that its label
/// stands out on a picture too, and takes a tint when pressed. Both take the
/// height of the wall, so that they line up side by side. A screen has at most
/// one primary button. A null [onPressed] disables the button.
class AppButton extends StatelessWidget {
  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  }) : _kind = _Kind.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  }) : _kind = _Kind.secondary;

  final String label;
  final VoidCallback? onPressed;

  /// Shows a spinner in the place of [label], while what the button starts is
  /// under way.
  final bool busy;
  final _Kind _kind;

  @override
  Widget build(BuildContext context) {
    final primary = _kind == _Kind.primary;
    final color = primary ? AppColors.textOnAction : AppColors.action;
    final content = busy
        ? SizedBox.square(
            dimension: AppSize.icon,
            child: CircularProgressIndicator(
              color: color,
              strokeWidth: AppStroke.outline,
            ),
          )
        : Text(label, style: AppText.label.copyWith(color: color));
    final tinted = Color.alphaBlend(AppColors.actionTint, AppColors.surface);
    final shape = BorderRadius.circular(AppRadius.pill);
    return Pressable(
      onPressed: onPressed,
      builder: (context, pressed) => TweenAnimationBuilder<double>(
        tween: Tween(end: pressed ? 1.0 : 0.0),
        duration: AppMotion.press,
        curve: AppMotion.pressCurve,
        builder: (context, t, _) {
          final sink = primary ? AppDepth.button * t : 0.0;
          return Stack(
            fit: StackFit.passthrough,
            children: [
              if (primary)
                Positioned.fill(
                  top: AppDepth.button,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.actionPressed,
                      borderRadius: shape,
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(
                  top: sink,
                  bottom: AppDepth.button - sink,
                ),
                child: Container(
                  height: AppSize.button,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s6),
                  decoration: BoxDecoration(
                    color: primary
                        ? Color.lerp(
                            AppColors.action,
                            AppColors.actionPressed,
                            t,
                          )
                        : Color.lerp(AppColors.surface, tinted, t),
                    borderRadius: shape,
                    border: primary
                        ? null
                        : Border.all(
                            color: AppColors.action,
                            width: AppStroke.outline,
                          ),
                  ),
                  child: Center(widthFactor: 1, child: content),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
