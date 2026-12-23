import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

// The design tokens of docs/04-design-system.md. Components use only the
// semantic classes below; the raw values stay private.

const _teal200 = Color(0xFF9FE3DA);
const _teal500 = Color(0xFF19B5A5);
const _teal700 = Color(0xFF0E7F75);
const _teal900 = Color(0xFF0A4F4A);
const _water200 = Color(0xFFBFEFFF);
const _water500 = Color(0xFF4FB8E8);
const _water700 = Color(0xFF2E8FC2);
const _ink900 = Color(0xFF10253A);
const _ink700 = Color(0xFF24405A);
const _ink600 = Color(0xFF4A6076);
const _coral500 = Color(0xFFFF5A5F);
const _coral700 = Color(0xFFD93A40);
const _coral800 = Color(0xFFB3262D);
const _sun400 = Color(0xFFFFC83D);
const _sun600 = Color(0xFFB77A00);
const _orange500 = Color(0xFFFF8A3D);
const _orange700 = Color(0xFFD9621A);
const _cream = Color(0xFFFFF8EC);
const _white = Color(0xFFFFFFFF);

abstract final class AppColors {
  static const shellBase = _teal500;
  static const shellHighlight = _teal200;
  static const shellShade = _teal700;
  static const shellEdge = _teal900;
  static const waterTop = _water200;
  static const waterBottom = _water500;
  static final waterBand = _white.withValues(alpha: 0.1);
  static const tankFloor = _water700;
  static final bubble = _white.withValues(alpha: 0.6);
  static const bubbleOutline = _white;
  static const outline = _ink700;
  static final plasticSheen = _white.withValues(alpha: 0.35);
  static final plasticHighlight = _white.withValues(alpha: 0.5);
  static const ringA = _coral500;
  static const ringAShade = _coral700;
  static const ringB = _sun400;
  static const ringBShade = _sun600;
  static const pegNeutral = _cream;
  static const pumpBase = _orange500;
  static const pumpShade = _orange700;
  static const surface = _cream;
  static const textPrimary = _ink900;
  static const textSecondary = _ink600;
  static const textOnAction = _white;
  static const action = _teal700;
  static const actionPressed = _teal900;
  static final actionTint = action.withValues(alpha: 0.1);
  static const danger = _coral800;
  static final scrim = _ink900.withValues(alpha: 0.5);
  static final switchOff = _ink600.withValues(alpha: 0.3);
  static const switchThumb = _white;
}

abstract final class AppSpace {
  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s6 = 24.0;
  static const s8 = 32.0;
  static const s12 = 48.0;
}

abstract final class AppRadius {
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const shell = 40.0;
  static const pill = 999.0;
}

abstract final class AppText {
  static const family = 'Nunito';

  /// The most that the text size of the system enlarges the menus and dialogs.

  static final display = _nunito(40, 44, FontWeight.w800);
  static final title = _nunito(28, 34, FontWeight.w800);
  static final heading = _nunito(20, 26, FontWeight.w700);
  static final hud = _nunito(20, 24, FontWeight.w800);
  static final body = _nunito(16, 22, FontWeight.w600);
  static final label = _nunito(14, 18, FontWeight.w700);
  static final caption = _nunito(12, 16, FontWeight.w600);
}

// The font is one variable file, whose default weight is the thinnest; the
// weight axis is set as well as the weight, so that it never falls back.
TextStyle _nunito(double size, double lineHeight, FontWeight weight) =>
    TextStyle(
      fontFamily: AppText.family,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      color: AppColors.textPrimary,
    );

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
  static final md = BoxShadow(
    color: _ink900.withValues(alpha: 0.25),
    offset: const Offset(0, 4),
    blurRadius: 12,
  );
}

abstract final class AppDepth {
  static const pump = 6.0;
  static const pumpPressed = 1.0;
  static const button = 4.0;
}

abstract final class AppTouch {
  static const min = 48.0;
  static const pump = 88.0;
}

abstract final class AppMotion {
  static const press = Duration(milliseconds: 80);
  static const fast = Duration(milliseconds: 150);
  static const base = Duration(milliseconds: 250);
  static const pop = Duration(milliseconds: 400);
  static const fade = Duration(milliseconds: 600);

  static const pressCurve = Curves.easeOut;
  static const fastCurve = Curves.easeOut;
  static const baseCurve = Curves.easeOut;
  static const popCurve = Curves.easeOutBack;
  static const fadeCurve = Curves.linear;

  /// How far a dialog rises while it appears, as a fraction of its own size.
  static const dialogRise = Offset(0, 0.05);
}

abstract final class AppOpacity {
  static const disabled = 0.4;
  static const pumpPaused = 0.5;
  static const lockedPicture = 0.7;
}

abstract final class AppSize {
  static const button = 52.0;
  static const icon = 24.0;
  static const switchWidth = 56.0;
  static const switchHeight = 32.0;
  static const dialogMaxWidth = 360.0;
  static const modePicture = 56.0;
  static const bannerWidth = 320.0;
  static const bannerHeight = 50.0;
}

/// The fixed parts of the screens of docs/05-screens.md.
abstract final class AppLayout {
  static const hudHeight = 56.0;
  static const hudPillHeight = 36.0;
  static const pumpZoneHeight = 136.0;
  static const tankMaxWidth = 480.0;

  /// Of every page but the play screen.
  static const contentMaxWidth = 480.0;
}
