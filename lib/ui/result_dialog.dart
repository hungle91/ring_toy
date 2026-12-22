import 'package:material_ui/material_ui.dart';

import 'clock_text.dart';
import 'components/app_button.dart';
import 'components/app_dialog.dart';
import 'tokens.dart';

/// What the player chose in Kết quả.
enum ResultChoice { restart, home }

/// Opens Kết quả over the play screen, with the [time] of the round and the
/// [best] one if it is known. A tap beside it does not close it; the back
/// button does, and means [ResultChoice.home].
Future<ResultChoice> showResultDialog(
  BuildContext context, {
  required Duration time,
  required Duration? best,
  required bool isNewBest,
}) async =>
    await showAppDialog<ResultChoice>(
      context,
      barrierDismissible: false,
      builder: (context) => AppDialog(
        label: clockLabel(time),
        content: Column(
          children: [
            if (isNewBest) ...[
              const _NewBestBadge(),
              const SizedBox(height: AppSpace.s3),
            ],
            Text(
              clockText(time),
              semanticsLabel: clockLabel(time),
              style: AppText.display,
            ),
            if (best != null)
              Text(
                'Kỷ lục ${clockText(best)}',
                semanticsLabel: 'Kỷ lục ${clockLabel(best)}',
              ),
          ],
        ),
        actions: [
          AppButton.primary(
            label: 'Chơi lại',
            onPressed: () => Navigator.pop(context, ResultChoice.restart),
          ),
          AppButton.secondary(
            label: 'Màn hình chính',
            onPressed: () => Navigator.pop(context, ResultChoice.home),
          ),
        ],
      ),
    ) ??
    ResultChoice.home;

class _NewBestBadge extends StatelessWidget {
  const _NewBestBadge();

  // Nunito has no star.
  static const _star = Icon(
    Icons.star_rounded,
    size: AppSize.icon,
    color: AppColors.action,
  );

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reducedMotion ? 1 : 0, end: 1),
      duration: reducedMotion ? Duration.zero : AppMotion.pop,
      curve: AppMotion.popCurve,
      builder: (context, scale, badge) =>
          Transform.scale(scale: scale, child: badge),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _star,
          const SizedBox(width: AppSpace.s2),
          Flexible(
            child: Text(
              'Kỷ lục mới!',
              style: AppText.heading,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: AppSpace.s2),
          _star,
        ],
      ),
    );
  }
}
