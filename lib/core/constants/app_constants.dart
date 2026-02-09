import 'package:flutter/material.dart';

/// Константы приложения
/// 
/// Централизованное хранилище всех магических чисел и строк для обеспечения
/// единообразного стиля и легкости изменений дизайна по всему приложению.
class AppConstants {
  // ──────────────────────────────────────────────────────────────────
  // SPACING & PADDING
  // ──────────────────────────────────────────────────────────────────
  
  static const double paddingXSmall = 4;
  static const double padding2 = 2;
  static const double padding6 = 6;
  static const double paddingSmall = 8;
  static const double padding10 = 10;
  static const double paddingMedium = 12;
  static const double paddingLarge = 16;
  static const double padding20 = 20;
  static const double paddingXLarge = 24;
  static const double paddingXXLarge = 32;

  // ──────────────────────────────────────────────────────────────────
  // BORDER RADIUS
  // ──────────────────────────────────────────────────────────────────
  
  static const double borderRadius4 = 4;
  static const double borderRadiusSmall = 8;
  static const double borderRadiusMedium = 12;
  static const double borderRadiusLarge = 16;

  // ──────────────────────────────────────────────────────────────────
  // ICON SIZES
  // ──────────────────────────────────────────────────────────────────
  
  static const double iconSizeSmall = 16;
  static const double iconSize20 = 20;
  static const double iconSizeMedium = 24;
  static const double iconSize26 = 26;
  static const double iconSizeLarge = 32;
  static const double iconSizeXLarge = 48;
  static const double iconSizeXXLarge = 64;
  static const double iconSizeXXXLarge = 80;

  // ──────────────────────────────────────────────────────────────────
  // ANIMATION & DURATION
  // ──────────────────────────────────────────────────────────────────
  
  static const Duration durationFast = Duration(milliseconds: 200);
  static const Duration durationNormal = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);

  // ──────────────────────────────────────────────────────────────────
  // ELEVATION & SHADOWS
  // ──────────────────────────────────────────────────────────────────
  
  static const double elevationNone = 0;
  static const double elevationSmall = 2;
  static const double elevationMedium = 4;
  static const double elevationLarge = 8;

  // ──────────────────────────────────────────────────────────────────
  // OPACITY
  // ──────────────────────────────────────────────────────────────────
  
  static const double opacityXSmall = 0.05;
  static const double opacityLight = 0.1;
  static const double opacitySmall = 0.15;
  static const double opacityMedium = 0.15;
  static const double opacityMediumHigh = 0.3;
  static const double opacityStrong = 0.25;
  static const double opacityDisabled = 0.5;

  // ──────────────────────────────────────────────────────────────────
  // FONT SIZES & FONT WEIGHTS
  // ──────────────────────────────────────────────────────────────────
  
  static const double fontSizeSmall = 12;
  static const double fontSize11 = 11;
  static const double fontSize13 = 13;
  static const double fontSizeMedium = 14;
  static const double fontSizeBase = 16;
  static const double fontSizeLarge = 18;
  static const double fontSizeXLarge = 24;
  static const double fontSizeXXLarge = 32;
  static const double fontSizeTitle = 44;

  static const FontWeight fontWeightNormal = FontWeight.w400;
  static const FontWeight fontWeightMedium = FontWeight.w500;
  static const FontWeight fontWeightSemiBold = FontWeight.w600;
  static const FontWeight fontWeightBold = FontWeight.w900;

  // ──────────────────────────────────────────────────────────────────
  // SHADOW & BLUR
  // ──────────────────────────────────────────────────────────────────
  
  static const double shadowBlurRadius = 8;
  static const Offset shadowOffset = Offset(0, 4);
  static const Offset shadowOffsetSmall = Offset(0, 2);

  // ──────────────────────────────────────────────────────────────────
  // BORDERS & DIVIDERS
  // ──────────────────────────────────────────────────────────────────
  
  static const double borderWidth = 1;
  static const double dividerHeight = 1;
}
