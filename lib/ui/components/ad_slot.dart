import 'package:material_ui/material_ui.dart';

import '../../services/ads.dart';
import '../../services/purchases.dart';
import '../tokens.dart';

/// The place of [banner], which it disposes of as it goes. It keeps its size
/// whatever comes of the ad, so that no button moves under a finger, and takes
/// no room, nor its [padding], once the player owns the full version.
class AdSlot extends StatefulWidget {
  const AdSlot({
    super.key,
    required this.banner,
    required this.purchases,
    required this.padding,
  });

  final AdBanner banner;
  final Purchases? purchases;
  final EdgeInsets padding;

  @override
  State<AdSlot> createState() => _AdSlotState();
}

class _AdSlotState extends State<AdSlot> {
  @override
  void dispose() {
    widget.banner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.banner, widget.purchases]),
    builder: (context, _) {
      if (widget.purchases?.fullVersion ?? false) {
        return const SizedBox.shrink();
      }
      final ad = SizedBox(
        width: AppSize.bannerWidth,
        height: AppSize.bannerHeight,
        child: widget.banner.view,
      );
      return Padding(
        padding: widget.padding,
        child: Align(
          heightFactor: 1,
          child: widget.banner.failed
              ? ad
              : ColoredBox(color: AppColors.surface, child: ad),
        ),
      );
    },
  );
}
