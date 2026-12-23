import 'package:arcane_ui_theme/arcane_ui_theme.dart';
import 'package:test/test.dart';

void main() {
  test('a bitmap face takes whole multiples of its drawn size', () {
    expect(crispSize('ArcanePixel', 12), 14);
    expect(crispSize('ArcanePixel', 16), 14);
    expect(crispSize('ArcanePixel', 24), 14);
    expect(crispSize('ArcanePixel', 28), 28);
    expect(crispSize('ArcanePixelTitle', 28), 20);
    expect(crispSize('ArcanePixelTitle', 35), 40);
    expect(crispSize('ArcanePixelTitle', 63), 60);
  });

  test('an outline face keeps the size it was given', () {
    expect(crispSize('Inter', 17.6), 17.6);
  });

  test('silver edges are the ones Windows drew', () {
    final ClassicEdges edges = ClassicEdges.of(ArcaneTheme.win95.colors.roles!);
    expect(edges.highlight, 0xffffffff);
    expect(edges.light, closeTo(0xffdfdfdf, 0x010101));
    expect(edges.shade, 0xff808080);
    expect(edges.dark, 0xff000000);
  });

  test('both faces show a lit and a shaded edge', () {
    for (final Palette colors in <Palette>[
      ArcaneTheme.win95.colors,
      ArcaneTheme.win95.darkColors,
    ]) {
      final ThemePalette p = colors.roles!;
      final ClassicEdges edges = ClassicEdges.of(p);
      final List<double> steps = <double>[
        for (final int color in <int>[
          edges.highlight,
          edges.light,
          p.card,
          edges.shade,
          edges.dark,
        ])
          PaletteGenerator.relativeLuminance(color),
      ];
      expect(
        steps,
        orderedEquals(steps.toList()..sort((a, b) => b.compareTo(a))),
      );
      expect(
        contrastRatio(edges.highlight, p.card) >= 3 ||
            contrastRatio(edges.dark, p.card) >= 3,
        isTrue,
      );
    }
  });
}
