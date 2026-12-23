import 'package:flutter/material.dart';

/// Taken from the WeCollab creator app frames in Figma
/// (file ADtSEoaMgD5MJUeEQnlgW5, "Joli Screens").
///
/// Ink, accent and amber are the same values the web app uses; the supporting
/// greys, surfaces and pastels are the app's own.
abstract final class AppColors {
  // Text
  static const ink = Color(0xFF2A1A3E);
  static const body = Color(0xFF615673);
  static const faint = Color(0xFF9D90AD);
  static const disabled = Color(0xFFC2BACD);

  // Brand
  static const accent = Color(0xFF5E3A8C);
  static const amber = Color(0xFFF7B844);
  static const amberInk = Color(0xFF946200);

  // Surfaces
  static const white = Color(0xFFFFFFFF);
  static const page = Color(0xFFF5F3F8);
  static const lavender = Color(0xFFF3EFF9);
  static const lavenderDeep = Color(0xFFEADFF4);
  static const surfaceAlt = Color(0xFFF8F7FB);

  // Lines
  static const line = Color(0xFFECE8F2);
  static const line2 = Color(0xFFE8E3EF);
  static const lineSoft = Color(0xFFF0EDF5);

  // Status
  static const green = Color(0xFF3B6D11);
  static const greenSoft = Color(0xFFDCEBD5);
  static const rose = Color(0xFF8A3B5E);
  static const roseSoft = Color(0xFFF2E2EC);
  static const sandInk = Color(0xFF8A5220);
  static const sand = Color(0xFFF4E6CC);

  /// Pastel fills for campaign thumbnails, category tiles and avatars.
  static const pastels = <Color>[
    Color(0xFFEADFF4), // lilac
    Color(0xFFDCEBD5), // green
    Color(0xFFF2E2EC), // pink
    Color(0xFFDCE6F2), // blue
    Color(0xFFF4E6CC), // sand
    Color(0xFFF6DCD2), // peach
    Color(0xFFE6F3DA), // mint
    Color(0xFFFDE8EC), // blush
  ];

  /// A stable pastel for any string, so a venue keeps its colour.
  static Color pastelFor(String seed) {
    var h = 0;
    for (final c in seed.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return pastels[h % pastels.length];
  }
}
