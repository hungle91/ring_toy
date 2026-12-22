import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Fades a page in over the current one.
Route<void> appPageRoute(WidgetBuilder builder) {
  return PageRouteBuilder(
    transitionDuration: AppMotion.base,
    reverseTransitionDuration: AppMotion.base,
    pageBuilder: (context, _, _) => builder(context),
    transitionsBuilder: (context, animation, _, child) => FadeTransition(
      opacity: animation.drive(CurveTween(curve: AppMotion.baseCurve)),
      child: child,
    ),
  );
}
