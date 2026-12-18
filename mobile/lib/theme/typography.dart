import 'package:flutter/material.dart';

import 'colors.dart';

/// The design is set in BDO Grotesk, which is commercially licensed and can't
/// be bundled here. Inter Tight stands in: a close grotesque, and the face the
/// WeCollab web app already uses. Drop BDO Grotesk into assets/fonts/ and
/// change this constant (plus pubspec.yaml) to switch.
const String kFontFamily = 'InterTight';

/// Sizes, line heights and weights read off the Figma frames. The design uses
/// only weights 400 and 500 — large headings are regular, not bold.
abstract final class AppText {
  static const _f = kFontFamily;

  /// 28/34, -0.28 — screen titles ("Pick two times", "Brunch for two").
  static const title = TextStyle(
    fontFamily: _f,
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.28,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  /// 22/28 — large section headings ("Near you", a creator's name).
  static const h1 = TextStyle(
    fontFamily: _f,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  /// 20/26
  static const h2 = TextStyle(
    fontFamily: _f,
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  /// 18/24 — card headings ("Accounts", "You get").
  static const h3 = TextStyle(
    fontFamily: _f,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  /// 17/22 — list row titles.
  static const h4 = TextStyle(
    fontFamily: _f,
    fontSize: 17,
    height: 22 / 17,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  /// 16/22
  static const h5 = TextStyle(
    fontFamily: _f,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  /// 15/22 — body copy.
  static const body = TextStyle(
    fontFamily: _f,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
    color: AppColors.body,
  );

  /// 15/24 w500 — emphasised body, link text.
  static const bodyStrong = TextStyle(
    fontFamily: _f,
    fontSize: 15,
    height: 24 / 15,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  /// 14/24 w500 — the workhorse label: buttons, nav, pills, values.
  static const label = TextStyle(
    fontFamily: _f,
    fontSize: 14,
    height: 24 / 14,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  /// 14/20 — secondary lines under a title.
  static const sub = TextStyle(
    fontFamily: _f,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.body,
  );

  /// 13/18
  static const small = TextStyle(
    fontFamily: _f,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    color: AppColors.body,
  );

  /// 13/18 w500
  static const smallStrong = TextStyle(
    fontFamily: _f,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  /// 12/16 w500 — pill labels, badges.
  static const pill = TextStyle(
    fontFamily: _f,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  /// 12/16 w500, +0.48 — uppercase eyebrows ("TODAY", "NOTE FROM CUPCUP").
  static const eyebrow = TextStyle(
    fontFamily: _f,
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.48,
    fontWeight: FontWeight.w500,
    color: AppColors.body,
  );

  /// 11/14
  static const micro = TextStyle(
    fontFamily: _f,
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w400,
    color: AppColors.faint,
  );

  /// 10/16 w500 — count badges.
  static const badge = TextStyle(
    fontFamily: _f,
    fontSize: 10,
    height: 16 / 10,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );
}
