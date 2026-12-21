import 'package:material_ui/material_ui.dart';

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
      builder: (context) => AppDialog(
        title: 'Tạm dừng',
        actions: [
          AppButton.primary(
            label: 'Tiếp tục',
            onPressed: () => Navigator.pop(context, PauseChoice.resume),
          ),
          AppButton.secondary(
            label: 'Chơi lại',
            onPressed: () => Navigator.pop(context, PauseChoice.restart),
          ),
          AppButton.secondary(
            label: 'Thoát',
            onPressed: () => Navigator.pop(context, PauseChoice.quit),
          ),
        ],
      ),
    ) ??
    PauseChoice.resume;
