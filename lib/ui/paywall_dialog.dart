import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/purchases.dart';
import 'components/app_button.dart';
import 'components/app_dialog.dart';
import 'tokens.dart';

/// Opens the full version dialog: what the full version gives, its price from
/// the store, and buying or restoring it. With [restore] it starts a restore
/// at once. It closes itself once the full version is owned.
Future<void> showFullVersionDialog(
  BuildContext context,
  Purchases purchases, {
  bool restore = false,
}) {
  purchases.loadPrice();
  if (restore) purchases.restore();
  return showAppDialog<void>(
    context,
    builder: (_) => _FullVersionDialog(purchases),
  );
}

class _FullVersionDialog extends StatefulWidget {
  const _FullVersionDialog(this.purchases);

  final Purchases purchases;

  @override
  State<_FullVersionDialog> createState() => _FullVersionDialogState();
}

class _FullVersionDialogState extends State<_FullVersionDialog> {
  @override
  void initState() {
    super.initState();
    widget.purchases.addListener(_closeOnceOwned);
    // The store may have answered a restore before the dialog was built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _closeOnceOwned();
    });
  }

  @override
  void dispose() {
    widget.purchases.removeListener(_closeOnceOwned);
    super.dispose();
  }

  void _closeOnceOwned() {
    final purchases = widget.purchases;
    if (!purchases.fullVersion ||
        purchases.processing ||
        purchases.notice != null ||
        // Already closing: a pop would close the page under the dialog.
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.purchases,
    builder: (context, _) {
      final purchases = widget.purchases;
      final l10n = AppLocalizations.of(context);
      final price = purchases.price;
      final processing = purchases.processing;
      final notice = switch (purchases.notice) {
        null => null,
        PurchaseNotice.storeUnavailable => l10n.storeUnavailable,
        PurchaseNotice.purchaseFailed => l10n.purchaseFailed,
        PurchaseNotice.restoreNone => l10n.restoreNone,
      };
      return AppDialog(
        title: l10n.fullVersion,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final benefit in [l10n.benefitNoAds, l10n.benefitColorMode])
              Row(
                children: [
                  const Icon(
                    Icons.check_rounded,
                    size: AppSize.icon,
                    color: AppColors.action,
                  ),
                  const SizedBox(width: AppSpace.s2),
                  Expanded(child: Text(benefit)),
                ],
              ),
            const SizedBox(height: AppSpace.s3),
            Text(
              l10n.oneTime,
              style: AppText.caption.copyWith(color: AppColors.textSecondary),
            ),
            if (notice != null) ...[
              const SizedBox(height: AppSpace.s3),
              Text(
                notice,
                style: purchases.notice == PurchaseNotice.restoreNone
                    ? null
                    : AppText.body.copyWith(color: AppColors.danger),
              ),
            ],
          ],
        ),
        actions: [
          AppButton.primary(
            label: l10n.buy(price ?? l10n.noPrice),
            busy: purchases.loadingPrice || processing,
            onPressed: price == null || processing ? null : purchases.buy,
          ),
          AppButton.secondary(
            label: l10n.restorePurchase,
            onPressed: processing ? null : purchases.restore,
          ),
          AppButton.secondary(
            label: l10n.later,
            onPressed: processing ? null : () => Navigator.pop(context),
          ),
        ],
      );
    },
  );
}
