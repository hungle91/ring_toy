import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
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
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AppDialog(
          label: clockLabel(time, l10n),
          content: Column(
            children: [
              if (isNewBest) ...[
                const _NewBestBadge(),
                const SizedBox(height: AppSpace.s3),
              ],
              Text(
                clockText(time, l10n),
                semanticsLabel: clockLabel(time, l10n),
                style: AppText.display,
              ),
              if (best != null)
                Text(
                  l10n.bestTime(clockText(best, l10n)),
                  semanticsLabel: l10n.bestTime(clockLabel(best, l10n)),
                ),
            ],
          ),
          actions: [
            AppButton.primary(
              label: l10n.restart,
              onPressed: () => Navigator.pop(context, ResultChoice.restart),
            ),
            AppButton.secondary(
              label: l10n.home,
              onPressed: () => Navigator.pop(context, ResultChoice.home),
            ),
          ],
        );
      },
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
              AppLocalizations.of(context).newBest,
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
