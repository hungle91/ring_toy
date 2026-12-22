import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// What every page but the play screen shares: clear of the notch and the
/// system bars, at most [AppLayout.contentMaxWidth] wide in the middle, with
/// the text size of the system up to [AppText.maxScale].
class AppPage extends StatelessWidget {
  const AppPage({super.key, this.background, required this.child});

  /// Covers the whole screen, under the system bars too. Its sides are cut off
  /// on a long phone and its top and bottom on a tablet.
  final ImageProvider? background;
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: AppText.maxScale,
    child: Scaffold(
      body: Container(
        decoration: switch (background) {
          null => null,
          final image => BoxDecoration(
            // Seen only until the picture is decoded.
            color: AppColors.waterTop,
            image: DecorationImage(image: image, fit: BoxFit.cover),
          ),
        },
        child: SafeArea(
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
    ),
  );
}
