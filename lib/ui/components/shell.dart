import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// The plastic body of the toy, as large as the space it is given, with
/// [child] on it. One picture serves every screen: its corners keep their size
/// and only the straight sides and the plain middle stretch.
class Shell extends StatelessWidget {
  const Shell({super.key, required this.child});

  final Widget child;

  static const image = AssetImage('assets/images/shell.webp');

  // The picture is 1152 × 2048, three of its pixels to a logical pixel. The
  // corners, in logical pixels, hold the whole curve and its glints.
  static const _scale = 3.0;
  static const _corner = 48.0;
  static const _middle = Rect.fromLTRB(
    _corner,
    _corner,
    1152 / _scale - _corner,
    2048 / _scale - _corner,
  );

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      // Seen only until the picture is decoded.
      color: AppColors.shellBase,
      borderRadius: BorderRadius.circular(AppRadius.shell),
      image: const DecorationImage(
        image: image,
        scale: _scale,
        centerSlice: _middle,
      ),
    ),
    child: child,
  );
}
