import 'package:flutter/material.dart';

import 'colors.dart';

const String kFontFamily = 'InterTight';

/// Type ramp. Display and heading sizes carry the tight tracking the web app
/// uses (`tracking-[-0.02em]` and friends).
abstract final class AppText {
  static const display = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 34,
    height: 1.12,
    letterSpacing: -1.1,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const h1 = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 26,
    height: 1.18,
    letterSpacing: -0.6,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const h2 = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 21,
    height: 1.25,
    letterSpacing: -0.45,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const h3 = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 17,
    height: 1.3,
    letterSpacing: -0.3,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const bodyLg = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 15,
    height: 1.55,
    color: AppColors.body,
  );

  static const bodyMd = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 14,
    height: 1.5,
    color: AppColors.body,
  );

  static const bodySm = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 13,
    height: 1.45,
    color: AppColors.body,
  );

  static const label = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  static const caption = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 12,
    height: 1.35,
    color: AppColors.muted,
  );

  static const micro = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 11,
    height: 1.3,
    color: AppColors.faint,
  );

  static const button = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 15,
    height: 1.2,
    fontWeight: FontWeight.w500,
  );

  /// Tabular-ish number style for stats.
  static const stat = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 19,
    height: 1.15,
    letterSpacing: -0.4,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
}
