import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'pressable.dart';

/// A row that opens or picks something: its [label] with [trailing] at the end.
class AppRow extends StatelessWidget {
  const AppRow({
    super.key,
    required this.label,
    required this.trailing,
    required this.onPressed,
  });

  final String label;
  final Widget trailing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    builder: (context, pressed) => DecoratedBox(
      decoration: BoxDecoration(
        color: pressed ? AppColors.actionTint : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppTouch.min),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
          child: Row(
            children: [
              Expanded(child: Text(label, style: AppText.body)),
              const SizedBox(width: AppSpace.s4),
              trailing,
            ],
          ),
        ),
      ),
    ),
  );
}
