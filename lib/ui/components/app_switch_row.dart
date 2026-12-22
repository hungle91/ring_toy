import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'pressable.dart';

const _thumb = AppSize.switchHeight - 2 * AppSpace.s1;
const _halo = AppSize.switchHeight + AppSpace.s2;

/// A row of the settings: its [label], a [note] under it if given, and a switch
/// at the end. The whole row is the touch area, read out as one switch. A null
/// [onChanged] disables it.
class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow({
    super.key,
    required this.label,
    this.note,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String? note;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    final onChanged = this.onChanged;
    return MergeSemantics(
      child: Pressable(
        toggled: value,
        onPressed: onChanged == null ? null : () => onChanged(!value),
        builder: (context, pressed) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTouch.min),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: AppText.body),
                      if (note != null)
                        Text(
                          note,
                          style: AppText.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s4),
                _Switch(value: value, pressed: pressed),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({required this.value, required this.pressed});

  final bool value;
  final bool pressed;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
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
              curve: AppMotion.pressCurve,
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
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.switchThumb,
                boxShadow: [AppShadow.sm],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
