import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// The card of a dialog: [title], then [content], then [actions] from top to
/// bottom, each as wide as the card. Show it with [showAppDialog].
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    this.title,
    this.label,
    this.content,
    this.actions = const [],
  }) : assert(title != null || label != null);

  final String? title;

  /// Read out when the dialog opens, instead of [title].
  final String? label;
  final Widget? content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final content = this.content;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSize.dialogMaxWidth),
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: label ?? title,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: [AppShadow.md],
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.s6),
                child: Material(
                  type: MaterialType.transparency,
                  textStyle: AppText.body,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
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
  final reducedMotion = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: AppColors.scrim,
    transitionDuration: reducedMotion ? Duration.zero : AppMotion.base,
    pageBuilder: (context, _, _) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppText.maxScale,
      child: SafeArea(child: Builder(builder: builder)),
    ),
    transitionBuilder: (context, animation, _, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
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
