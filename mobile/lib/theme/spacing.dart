import 'package:flutter/material.dart';

/// The frames are 402 wide with 16px gutters; cards sit at 370 with 20px of
/// padding inside, giving a 330 content column. Campaign detail uses 20px
/// gutters (362 content).
abstract final class Layout {
  static const double frameWidth = 402;
  static const double gutter = 16;
  static const double gutterWide = 20;
  static const double cardPadding = 20;

  /// Height of the floating nav plus the gap beneath content.
  static const double navClearance = 96;
}

abstract final class Insets {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

abstract final class Corners {
  /// Cards and sections.
  static const BorderRadius card = BorderRadius.all(Radius.circular(16));

  /// Hero tiles and large media.
  static const BorderRadius hero = BorderRadius.all(Radius.circular(18));

  /// Sheets and the campaign content panel.
  static const BorderRadius sheet = BorderRadius.all(Radius.circular(20));

  /// Buttons.
  static const BorderRadius button = BorderRadius.all(Radius.circular(12));

  /// Portfolio tiles, small media.
  static const BorderRadius tile = BorderRadius.all(Radius.circular(10));

  /// Thumbnails in list rows.
  static const BorderRadius thumb = BorderRadius.all(Radius.circular(16));

  /// Chips, pills, the nav bar.
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}

abstract final class Gaps {
  static const h2 = SizedBox(height: 2);
  static const h4 = SizedBox(height: 4);
  static const h6 = SizedBox(height: 6);
  static const h8 = SizedBox(height: 8);
  static const h10 = SizedBox(height: 10);
  static const h12 = SizedBox(height: 12);
  static const h16 = SizedBox(height: 16);
  static const h20 = SizedBox(height: 20);
  static const h24 = SizedBox(height: 24);
  static const h28 = SizedBox(height: 28);
  static const h32 = SizedBox(height: 32);

  static const w4 = SizedBox(width: 4);
  static const w6 = SizedBox(width: 6);
  static const w8 = SizedBox(width: 8);
  static const w10 = SizedBox(width: 10);
  static const w12 = SizedBox(width: 12);
  static const w16 = SizedBox(width: 16);
  static const w20 = SizedBox(width: 20);
}
