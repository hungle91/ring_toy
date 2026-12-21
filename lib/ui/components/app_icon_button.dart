import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'pressable.dart';

/// Take [icon] from the rounded Material set, such as `Icons.settings_rounded`.
/// [label] is what a screen reader says, so it is required.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onPressed: onPressed,
    builder: (context, pressed) => AnimatedContainer(
      duration: AppMotion.press,
      curve: AppMotion.pressCurve,
      width: AppTouch.min,
      height: AppTouch.min,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: pressed ? AppColors.actionTint : null,
      ),
      child: Icon(icon, size: AppSize.icon, color: AppColors.textPrimary),
    ),
  );
}
