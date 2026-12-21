import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'pressable.dart';

enum _Kind { primary, secondary }

/// The primary button sits on a wall and sinks into it when pressed; the
/// secondary one is an outline that fills with a tint. Both take the height of
/// the wall, so that they line up side by side. A screen has at most one
/// primary button. A null [onPressed] disables the button.
class AppButton extends StatelessWidget {
  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
  }) : _kind = _Kind.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
  }) : _kind = _Kind.secondary;

  final String label;
  final VoidCallback? onPressed;
  final _Kind _kind;

  @override
  Widget build(BuildContext context) {
    final primary = _kind == _Kind.primary;
    final text = Text(
      label,
      style: AppText.label.copyWith(
        color: primary ? AppColors.textOnAction : AppColors.action,
      ),
    );
    final clear = AppColors.action.withValues(alpha: 0);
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
                        : Color.lerp(clear, AppColors.actionTint, t),
                    borderRadius: shape,
                    border: primary
                        ? null
                        : Border.all(
                            color: AppColors.action,
                            width: AppStroke.outline,
                          ),
                  ),
                  child: Center(widthFactor: 1, child: text),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
