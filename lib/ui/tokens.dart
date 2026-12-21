import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

// The design tokens of docs/04-design-system.md that the play screen needs.
// Components use only the semantic classes below; the raw values stay private.

const _teal500 = Color(0xFF19B5A5);
const _teal900 = Color(0xFF0A4F4A);
const _water200 = Color(0xFFBFEFFF);
const _water500 = Color(0xFF4FB8E8);
const _water700 = Color(0xFF2E8FC2);
const _ink900 = Color(0xFF10253A);
const _ink700 = Color(0xFF24405A);
const _coral500 = Color(0xFFFF5A5F);
const _coral700 = Color(0xFFD93A40);
const _sun400 = Color(0xFFFFC83D);
const _sun600 = Color(0xFFB77A00);
const _orange500 = Color(0xFFFF8A3D);
const _orange700 = Color(0xFFD9621A);
const _cream = Color(0xFFFFF8EC);
const _white = Color(0xFFFFFFFF);

abstract final class AppColors {
  static const shellBase = _teal500;
  static const shellEdge = _teal900;
  static const waterTop = _water200;
  static const waterBottom = _water500;
  static final waterBand = _white.withValues(alpha: 0.1);
  static const tankFloor = _water700;
  static final bubble = _white.withValues(alpha: 0.6);
  static const bubbleOutline = _white;
  static const outline = _ink700;
  static const ringA = _coral500;
  static const ringAShade = _coral700;
  static const ringB = _sun400;
  static const ringBShade = _sun600;
  static const pegNeutral = _cream;
  static const surface = _cream;
  static const textPrimary = _ink900;
  static const pumpBase = _orange500;
  static const pumpShade = _orange700;
  static final plasticSheen = _white.withValues(alpha: 0.35);
  static final plasticHighlight = _white.withValues(alpha: 0.5);
}

abstract final class AppSpace {
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s6 = 24.0;
}

abstract final class AppRadius {
  static const lg = 24.0;
  static const shell = 40.0;
  static const pill = 999.0;
}

abstract final class AppText {
  static const hud = TextStyle(
    fontSize: 20,
    height: 24 / 20,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );
}

abstract final class AppStroke {
  static const outline = 2.0;
  static const edge = 3.0;
  static const bubble = 1.0;
}

/// Bubble diameters in logical pixels, whatever the size of the tank.
abstract final class AppBubble {
  static const smallest = 4.0;
  static const largest = 12.0;
}

abstract final class AppShadow {
  static final sm = BoxShadow(
    color: _ink900.withValues(alpha: 0.2),
    offset: const Offset(0, 2),
    blurRadius: 4,
  );
}

abstract final class AppDepth {
  static const pump = 6.0;
  static const pumpPressed = 1.0;
}

abstract final class AppTouch {
  static const pump = 88.0;
}

abstract final class AppMotion {
  static const press = Duration(milliseconds: 80);
  static const pressCurve = Curves.easeOut;
}

/// The fixed parts of the play screen of docs/05-screens.md.
abstract final class AppLayout {
  static const hudHeight = 56.0;
  static const hudPillHeight = 36.0;
  static const pumpZoneHeight = 136.0;
  static const tankMaxWidth = 480.0;
}
