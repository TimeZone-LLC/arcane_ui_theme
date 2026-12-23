part of '../arcane_ui_theme.dart';

const Map<String, double> _strikes = <String, double>{
  'ArcanePixel': 14,
  'ArcanePixelMono': 14,
  'ArcanePixelTitle': 20,
};

/// Whether [family] is drawn in pixels instead of outlines.
bool isBitmapFace(String family) => _strikes.containsKey(family);

/// The size nearest to [size] that puts [family] on whole pixels. A bitmap
/// face has one drawn size and blurs between its multiples, while an outline
/// face takes any size.
double crispSize(String family, double size) {
  final double? strike = _strikes[family];
  if (strike == null) return size;
  return strike * math.max(1, (size / strike + .25).floor());
}
