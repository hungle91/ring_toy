import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// What every page but the play screen shares: clear of the notch and the
/// system bars, at most [AppLayout.contentMaxWidth] wide in the middle, with
/// the text size of the system up to [AppText.maxScale].
class AppPage extends StatelessWidget {
  const AppPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: AppText.maxScale,
    child: Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.contentMaxWidth,
            ),
            child: child,
          ),
        ),
      ),
    ),
  );
}
