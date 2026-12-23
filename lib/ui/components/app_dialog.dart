import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// The card of a dialog: [title], then [content], then [actions] from top to
/// bottom, each as wide as the card. Show it with [showAppDialog].
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const [],
    this.footer,
  });

  final String? title;
  final Widget? content;
  final List<Widget> actions;

  /// Lies under the actions, as wide as the card itself, which then comes
  /// closer to the sides of the screen: a banner is wider than the actions.
  final Widget? footer;

  static const _marginWithFooter = AppSpace.s4;

  /// The narrowest screen on which a [footer] can be [width] wide.
  static double screenWidthFor(double width) => width + 2 * _marginWithFooter;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final content = this.content;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(
          footer == null ? AppSpace.s6 : _marginWithFooter,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSize.dialogMaxWidth),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: [AppShadow.md],
            ),
            child: Material(
              type: MaterialType.transparency,
              textStyle: AppText.body,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpace.s6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (title != null) Text(title, style: AppText.title),
                        if (title != null && content != null)
                          const SizedBox(height: AppSpace.s3),
                        ?content,
                        if (actions.isNotEmpty)
                          const SizedBox(height: AppSpace.s6),
                        for (final (i, action) in actions.indexed) ...[
                          if (i > 0) const SizedBox(height: AppSpace.s3),
                          action,
                        ],
                      ],
                    ),
                  ),
                  ?footer,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens [builder]'s dialog over the current page with the Navigator of the
/// app; pop it with `Navigator.pop`, optionally with a result.
Future<T?> showAppDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: AppColors.scrim,
    transitionDuration: AppMotion.base,
    pageBuilder: (context, _, _) => SafeArea(child: Builder(builder: builder)),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.baseCurve,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: AppMotion.dialogRise,
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
