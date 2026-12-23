part of '../arcane_ui_theme.dart';

/// The four colors of a Windows 95 edge, mixed from the face they stand on.
/// Raised controls run from [highlight] and [light] at the top left to [shade]
/// and [dark] at the bottom right. Wells swap the corners.
class ClassicEdges {
  final int highlight, light, shade, dark;
  const ClassicEdges._(this.highlight, this.light, this.shade, this.dark);

  factory ClassicEdges.of(ThemePalette palette) {
    const int black = 0xff000000, white = 0xffffffff;
    int mix(int over, double amount) =>
        PaletteGenerator.blendColors(over, palette.card, amount);
    return palette.isDark
        ? ClassicEdges._(mix(white, .5), mix(white, .16), mix(black, .5), black)
        : ClassicEdges._(white, mix(white, .5), mix(black, 1 / 3), black);
  }

  /// The dotted lines of a tree and the box of its nodes, seen on a well.
  int branch(ThemePalette palette) => palette.isDark ? highlight : shade;

  /// The checker that fills a scroll track or a button that stays down.
  int dither(ThemePalette palette) => palette.isDark ? light : highlight;
}
