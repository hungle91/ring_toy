import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// The theme of the app, built from the tokens, so that the Material widgets
/// without a style of their own still use Nunito and the palette.
ThemeData buildTheme() => ThemeData(
  fontFamily: AppText.family,
  scaffoldBackgroundColor: AppColors.surface,
  colorScheme: const ColorScheme.light(
    primary: AppColors.action,
    onPrimary: AppColors.textOnAction,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    error: AppColors.danger,
  ),
  textTheme: TextTheme(
    displayMedium: AppText.display,
    titleLarge: AppText.title,
    titleMedium: AppText.heading,
    bodyMedium: AppText.body,
    labelLarge: AppText.label,
    bodySmall: AppText.caption,
  ),
);
