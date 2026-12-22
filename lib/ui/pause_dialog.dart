import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'components/app_button.dart';
import 'components/app_dialog.dart';

/// What the player chose in Tạm dừng.
enum PauseChoice { resume, restart, quit }

/// Opens Tạm dừng over the play screen. A tap beside it does not close it;
/// the back button does, and means [PauseChoice.resume].
Future<PauseChoice> showPauseDialog(BuildContext context) async =>
    await showAppDialog<PauseChoice>(
      context,
      barrierDismissible: false,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AppDialog(
          title: l10n.paused,
          actions: [
            AppButton.primary(
              label: l10n.resume,
              onPressed: () => Navigator.pop(context, PauseChoice.resume),
            ),
            AppButton.secondary(
              label: l10n.restart,
              onPressed: () => Navigator.pop(context, PauseChoice.restart),
            ),
            AppButton.secondary(
              label: l10n.quit,
              onPressed: () => Navigator.pop(context, PauseChoice.quit),
            ),
          ],
        );
      },
    ) ??
    PauseChoice.resume;
