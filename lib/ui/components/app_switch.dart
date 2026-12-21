import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'pressable.dart';

const _thumb = AppSize.switchHeight - 2 * AppSpace.s1;
const _halo = AppSize.switchHeight + AppSpace.s2;

/// A null [onChanged] disables the switch. A settings row wraps it so that the
/// whole row is the touch area, and gives the row the label.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return Pressable(
      toggled: value,
      onPressed: onChanged == null ? null : () => onChanged(!value),
      builder: (context, pressed) => SizedBox(
        width: AppSize.switchWidth,
        height: AppTouch.min,
        child: Center(
          child: AnimatedContainer(
            duration: AppMotion.fast,
            curve: AppMotion.fastCurve,
            width: AppSize.switchWidth,
            height: AppSize.switchHeight,
            padding: const EdgeInsets.all(AppSpace.s1),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            decoration: BoxDecoration(
              color: value ? AppColors.action : AppColors.switchOff,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: SizedBox.square(
              dimension: _thumb,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  OverflowBox(
                    maxWidth: _halo,
                    maxHeight: _halo,
                    child: AnimatedOpacity(
                      opacity: pressed ? 1 : 0,
                      duration: AppMotion.press,
                      child: SizedBox.square(
                        dimension: _halo,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.actionTint,
                          ),
                        ),
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.switchThumb,
                      boxShadow: [AppShadow.sm],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
