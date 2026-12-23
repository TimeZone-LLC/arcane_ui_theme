import 'dart:math' as math;

import 'package:arcane_ui_theme/arcane_ui_theme.dart';
import 'package:test/test.dart';

void main() {
  test('prints only in NeuComic, and not in high contrast', () {
    const ArcaneTheme theme = ArcaneTheme.neuComic;
    expect(ComicPrint.of(theme)?.palette, same(theme.colors.roles));
    expect(ComicPrint.of(ArcaneTheme.neubrutalism), isNull);
    expect(ComicPrint.of(theme.preferences(highContrast: true)), isNull);
  });

  for (final Palette colors in [
    ArcaneTheme.neuComic.colors,
    ArcaneTheme.neuComic.darkColors,
  ]) {
    final ThemePalette p = colors.roles!;
    final ComicPrint print = ComicPrint(p);

    group(p.isDark ? 'dark page' : 'light page', () {
      test('inks every panel with a line that shows on page and card', () {
        for (final int paper in [p.background, p.card, p.input, print.tone]) {
          expect(contrastRatio(print.line, paper), greaterThan(7));
          expect(contrastRatio(print.rule, paper), greaterThan(3));
        }
      });

      test('keeps error text readable on page, card and field', () {
        for (final int paper in [p.background, p.card, p.input]) {
          expect(contrastRatio(print.alarm, paper), greaterThanOrEqualTo(4.5));
        }
      });

      test('keeps text readable over dots and captions', () {
        for (final int under in [print.tone, print.dot]) {
          expect(contrastRatio(p.foreground, under), greaterThanOrEqualTo(4.5));
        }
        expect(contrastRatio(print.captionInk, print.caption), greaterThan(7));
        expect(contrastRatio(print.captionInk, p.accentHover), greaterThan(7));
        for (final (int fill, int ink) in [
          (p.primary, p.primaryForeground),
          (p.success, p.successForeground),
          (p.warning, p.warningForeground),
          (p.info, p.infoForeground),
        ]) {
          expect(
            contrastRatio(
              PaletteGenerator.blendColors(0xff000000, fill, .2),
              ink,
            ),
            greaterThan(3),
          );
        }
      });

      test('names each role in an ink of its own', () {
        final Set<int> inks = {
          for (final ButtonVariant role in const [
            ButtonVariant.primary,
            ButtonVariant.success,
            ButtonVariant.warning,
            ButtonVariant.destructive,
            ButtonVariant.info,
          ])
            colors.textInk(colors.fill(role)),
        };
        expect(inks, hasLength(5));
        expect(inks, isNot(contains(p.foreground)));
        for (final int ink in inks) {
          expect(contrastRatio(ink, p.card), greaterThanOrEqualTo(4.5));
          expect(contrastRatio(ink, p.background), greaterThanOrEqualTo(4.5));
        }
      });

      test('a pressed button has the darkest print', () {
        final ArcaneTheme theme = ArcaneTheme.neuComic.preferences(
          dark: p.isDark,
        );
        double light(int color) => PaletteGenerator.relativeLuminance(color);
        for (final ButtonVariant variant in const [
          ButtonVariant.primary,
          ButtonVariant.success,
          ButtonVariant.warning,
          ButtonVariant.destructive,
          ButtonVariant.info,
        ]) {
          final ButtonFace face = theme.buttonFace(variant, ButtonSize.md)!;
          expect(light(face.heldFill), lessThan(light(face.fill)));
          expect(light(face.heldFill), lessThan(light(face.hoverFill)));
        }
      });

      test('stars stay in sight on the plate under the pointer', () {
        final ArcaneTheme theme = ArcaneTheme.neuComic.preferences(
          dark: p.isDark,
        );
        // A light star reads by its ink line, a dark one also by its yellow.
        final List<int> marks = [print.line, if (p.isDark) p.warning];
        final ButtonFace face = theme.buttonFace(
          ButtonVariant.ghost,
          ButtonSize.sm,
          drawn: true,
        )!;
        expect(face.hoverFill, isNot(face.heldFill));
        for (final int plate in [face.hoverFill, face.heldFill]) {
          for (final int mark in marks) {
            expect(contrastRatio(mark, plate), greaterThanOrEqualTo(3));
          }
        }
      });

      test('only the primary button slips out of register', () {
        final ArcaneTheme theme = ArcaneTheme.neuComic.preferences(
          dark: p.isDark,
        );
        for (final ButtonVariant variant in ButtonVariant.values) {
          final ButtonFace face = theme.buttonFace(variant, ButtonSize.md)!;
          expect(face.slip > 0, variant == ButtonVariant.primary);
          expect(face.shadowOffset, 0);
          expect(face.font, 'ArcaneComic');
        }
      });
    });
  }

  test('a frame never keeps one width along a side', () {
    final [topLeft, topRight, bottomRight, bottomLeft] = ComicPrint.frame(
      200,
      100,
      3,
    );
    // The inside is straight, so a corner further out means a heavier line.
    expect(topRight.$2, lessThan(topLeft.$2));
    expect(bottomLeft.$1, lessThan(topLeft.$1));
    expect(bottomRight.$1, greaterThan(topRight.$1));
    expect(bottomRight.$2, greaterThan(bottomLeft.$2));
    expect(bottomRight.$1 - 200, closeTo(3 * ComicPrint.frameReach, .0001));
  });

  test('a chosen tab stands open and climbs inside its head', () {
    final (:List<(double, double)> outside, :List<(double, double)> inside) =
        ComicPrint.tab(120, 44);
    expect(outside, hasLength(inside.length));
    for (final List<(double, double)> line in [outside, inside]) {
      expect(line.first.$2, 44);
      expect(line.last.$2, 44);
      expect(line[2].$2, lessThan(line[1].$2));
      expect(line[1].$2, lessThanOrEqualTo(ComicPrint.tabHead));
    }
  });

  test('shock lines point at the middle and thin out behind the first', () {
    final List<List<(double, double)>> rays = ComicPrint.rays();
    double width(List<(double, double)> ray) {
      final [_, (double ax, double ay), (double bx, double by)] = ray;
      return math.sqrt(math.pow(ax - bx, 2) + math.pow(ay - by, 2));
    }

    expect(rays.first.first.$1, closeTo(0, .0001));
    expect(rays.first.first.$2, isNegative);
    expect(rays[1].first.$1, isNegative);
    for (int i = 1; i < rays.length; i++) {
      expect(width(rays[i]), lessThan(width(rays[i - 1])));
    }
  });

  test('a stamp stays inside its box and closes on every side', () {
    for (final (double width, double height) in const [
      (24.0, 24.0),
      (61.0, 26.0),
      (320.0, 40.0),
    ]) {
      final List<(double, double)> edge = ComicPrint.stamp(width, height);
      expect(edge.map((point) => point.$1).reduce(math.min), 1);
      expect(edge.map((point) => point.$1).reduce(math.max), width - 1);
      expect(edge.map((point) => point.$2).reduce(math.min), 1);
      expect(edge.map((point) => point.$2).reduce(math.max), height - 1);
    }
  });

  test('a burst fits its unit circle and has uneven spikes', () {
    final List<(double, double)> points = ComicPrint.burst();
    final List<double> reach = [
      for (final (double x, double y) in points) math.sqrt(x * x + y * y),
    ];
    expect(points, hasLength(24));
    expect(reach.reduce(math.max), closeTo(1, .0001));
    expect({
      for (int i = 0; i < reach.length; i += 2) reach[i].toStringAsFixed(2),
    }, hasLength(greaterThan(4)));
  });

  test('dots of a chosen item grow towards its lower edge', () {
    expect(
      ComicPrint.rampRadius(0),
      greaterThan(ComicPrint.rampRadius(ComicPrint.rampHeight)),
    );
    expect(
      ComicPrint.rampRadius(100),
      ComicPrint.rampRadius(ComicPrint.rampHeight),
    );
  });
}
