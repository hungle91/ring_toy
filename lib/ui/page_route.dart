import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Fades a page in over the one that [context] is on, or shows it at once when
/// motion is reduced.
Route<void> appPageRoute(BuildContext context, WidgetBuilder builder) {
  final duration = MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : AppMotion.base;
  return PageRouteBuilder(
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    // As in MaterialPageRoute: a screen reader is told that the page changed.
    pageBuilder: (context, _, _) => Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: builder(context),
    ),
    transitionsBuilder: (context, animation, _, child) => FadeTransition(
      opacity: animation.drive(CurveTween(curve: AppMotion.baseCurve)),
      child: child,
    ),
  );
}
