import 'package:arcane_ui_theme/arcane_ui_theme.dart';
import 'package:test/test.dart';

const Set<String> _openFamilies = {
  'Inter',
  'Space Grotesk',
  'Hack',
  'ArcaneMono',
  'ArcaneComic',
  'ArcaneCells',
  'ArcanePixel',
  'ArcanePixelMono',
  'ArcanePixelTitle',
  'Bangers',
  'Syne',
  'Space Mono',
  'Source Serif 4',
  'Hanken Grotesk',
  'Source Serif 4 Display',
};

const List<ButtonVariant> _roles = [
  ButtonVariant.primary,
  ButtonVariant.success,
  ButtonVariant.warning,
  ButtonVariant.destructive,
  ButtonVariant.info,
];

void main() {
  test('built-in presets pass the full preference matrix', () {
    expect(validateThemes(ArcaneTheme.presets), isEmpty);
  });

  test('every family has exactly one preset', () {
    expect([
      for (final theme in ArcaneTheme.presets) theme.controls.buttonStyle,
    ], unorderedEquals(ButtonStyleId.values));
  });

  test('Studio follows Arcane and holds the dense metrics', () {
    const ArcaneTheme studio = ArcaneTheme.studio;
    expect(ArcaneTheme.presets.take(2), [ArcaneTheme.arcane, studio]);
    expect(studio.controls.buttonStyle, ButtonStyleId.studio);
    expect(studio.bodySize, 13);
    expect(studio.controls.fontSize, 13);
    expect(studio.targetSize, 44);
    expect(studio.elevation, 0);
    expect(studio.borderWidth, 1);
    expect(studio.transitions.fast.duration, Duration.zero);
    expect(studio.transitions.base.duration, Duration.zero);
  });

  test('Studio keeps marks and field edges visible on its surfaces', () {
    for (final Palette palette in [
      ArcaneTheme.studio.colors,
      ArcaneTheme.studio.darkColors,
    ]) {
      final ThemePalette p = palette.roles!;
      final String mode = p.isDark ? 'dark' : 'light';
      final Map<String, int> surfaces = {
        'page': p.background,
        'navigation': p.backgroundSecondary,
        'stripe': p.backgroundTertiary,
        'panel': p.card,
        'filled panel': p.muted,
      };
      expect(
        contrastRatio(p.muted, p.background),
        greaterThan(1.15),
        reason: '$mode filled panel on the page',
      );
      expect(
        contrastRatio(p.muted, p.card),
        greaterThan(1.08),
        reason: '$mode filled panel beside a plain one',
      );
      final Map<String, int> rows = {
        ...surfaces,
        'hover': p.accent,
        'selection': p.accentContainer,
      };
      for (final MapEntry(key: String name, value: int fill) in rows.entries) {
        for (final (String label, int ink) in [
          ('ink', p.foreground),
          ('muted', p.mutedForeground),
          ('info', p.info),
          ('destructive', p.destructive),
          ('success', p.success),
          ('warning', p.warning),
        ]) {
          expect(
            contrastRatio(ink, fill),
            greaterThanOrEqualTo(4.5),
            reason: '$mode $label on $name',
          );
        }
        expect(
          contrastRatio(p.ring, fill),
          greaterThanOrEqualTo(3),
          reason: '$mode ring on $name',
        );
      }
      for (final MapEntry(key: String name, value: int fill)
          in surfaces.entries) {
        expect(
          contrastRatio(p.input, fill),
          greaterThanOrEqualTo(3),
          reason: '$mode field edge on $name',
        );
      }
    }
  });

  test('type goes down to 13 px and no smaller', () {
    List<String> issues({double body = 13, double control = 13}) =>
        validateTheme(
          ArcaneTheme(
            'Dense',
            columns: ArcaneTheme.grid,
            bodySize: body,
            controls: ControlConfig(fontSize: control),
          ),
        );
    expect(issues(), isEmpty);
    expect(issues(body: 12.5), ['Check text, spacing and control size']);
    expect(issues(control: 12.5), [
      'Check control heights, padding, type size and label gap',
    ]);
  });

  for (final theme in ArcaneTheme.presets) {
    group(theme.name, () {
      test('carries designed roles for light and dark', () {
        final light = theme.colors.roles, dark = theme.darkColors.roles;
        expect(light, isNotNull);
        expect(dark, isNotNull);
        expect(light!.isDark, isFalse);
        expect(dark!.isDark, isTrue);
        expect(
          PaletteGenerator.relativeLuminance(light.background),
          greaterThan(PaletteGenerator.relativeLuminance(dark.background)),
        );
        expect(theme.colors.background, light.background);
        expect(theme.colors.surface, light.card);
        expect(theme.colors.ink, light.foreground);
        expect(theme.colors.muted, light.mutedForeground);
        expect(theme.colors.accent, light.primary);
        expect(theme.colors.onAccent, light.primaryForeground);
      });

      test('sets its own type, corners and motion', () {
        expect(validatePreset(theme), isEmpty);
        final fonts = theme.fonts!;
        expect([
          fonts.sans,
          fonts.headingOrSans,
          fonts.controlOrSans,
          fonts.mono,
        ], everyElement(isIn(_openFamilies)));
        expect(theme.headingSize, greaterThan(theme.bodySize));
      });

      test('separates text and status colors from their surfaces', () {
        for (final palette in [theme.colors, theme.darkColors]) {
          final p = palette.roles!;
          for (final (label, ink, fill) in [
            ('page', p.foreground, p.background),
            ('card', p.cardForeground, p.card),
            ('popover', p.popoverForeground, p.popover),
            ('muted page', p.mutedForeground, p.background),
            ('muted card', p.mutedForeground, p.card),
            ('muted fill', p.mutedForeground, p.muted),
            ('secondary', p.secondaryForeground, p.secondary),
            ('accent', p.accentForeground, p.accent),
            ('destructive', p.destructiveForeground, p.destructive),
            ('success', p.successForeground, p.success),
            ('warning', p.warningForeground, p.warning),
            ('info', p.infoForeground, p.info),
          ]) {
            expect(
              contrastRatio(ink, fill),
              greaterThanOrEqualTo(4.5),
              reason: '${theme.name} ${p.isDark ? 'dark' : 'light'} $label',
            );
          }
        }
      });

      test('sets role colors as text that reads', () {
        for (final Palette palette in [theme.colors, theme.darkColors]) {
          final ThemePalette p = palette.roles!;
          for (final ButtonVariant role in _roles) {
            final int fill = palette.fill(role), ink = palette.textInk(fill);
            for (final (String label, int paper) in [
              ('page', p.background),
              ('card', p.card),
              ('muted fill', p.muted),
            ]) {
              expect(
                contrastRatio(ink, paper),
                greaterThanOrEqualTo(4.5),
                reason:
                    '${theme.name} ${p.isDark ? 'dark' : 'light'} ${role.name} on $label',
              );
            }
          }
        }
      });
    });
  }

  test('Neubrutalism sets its words in plain ink', () {
    final Palette light = ArcaneTheme.neubrutalism.colors;
    final Palette dark = ArcaneTheme.neubrutalism.darkColors;
    for (final ButtonVariant role in _roles) {
      expect(light.textInk(light.fill(role)), light.ink, reason: role.name);
    }
    expect(light.accentInk, light.ink);
    expect(dark.textInk(dark.fill(ButtonVariant.destructive)), dark.ink);
    for (final ButtonVariant role in [
      ButtonVariant.primary,
      ButtonVariant.success,
      ButtonVariant.warning,
      ButtonVariant.info,
    ]) {
      expect(dark.textInk(dark.fill(role)), dark.fill(role));
    }
  });

  test('accent text takes the accent role when the primary is too dark', () {
    final Palette night = ArcaneTheme.win95.darkColors;
    expect(night.textInk(night.accent), night.ink);
    expect(night.accentInk, night.roles!.accent);
    for (final ArcaneTheme theme in ArcaneTheme.presets) {
      for (final Palette palette in [theme.colors, theme.darkColors]) {
        final int ink = palette.accentInk;
        expect(
          contrastRatio(ink, palette.background),
          greaterThanOrEqualTo(4.5),
        );
        expect(contrastRatio(ink, palette.surface), greaterThanOrEqualTo(4.5));
        if (palette != night) expect(ink, palette.textInk(palette.accent));
      }
    }
  });

  test('a shifted tone of a seed reads on its muted fill', () {
    for (final int primary in [0xffffd23f, 0xffff4444, 0xff22c55e]) {
      final Palette palette = Palette.fromSeed(
        ThemeSeed(primary: primary, muted: 0xffece5d6),
      );
      final int ink = palette.textInk(primary);
      expect(ink, isNot(palette.ink));
      expect(
        contrastRatio(ink, palette.roles!.muted),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  test('Neon tells success from its accent', () {
    for (final palette in [
      ArcaneTheme.neon.colors,
      ArcaneTheme.neon.darkColors,
    ]) {
      expect(palette.roles!.success, isNot(palette.roles!.primary));
    }
  });

  test('a preset without its own design is reported', () {
    const bare = ArcaneTheme('Bare', columns: ArcaneTheme.grid);
    expect(validatePreset(bare), [
      'Preset is missing light color roles',
      'Preset is missing dark color roles',
      'Preset is missing its typefaces',
      'Preset is missing its corner radii',
      'Preset is missing its motion timings',
    ]);
    expect(validateThemes(const [bare]), isEmpty);
  });

  test('a palette keeps the six colors it was given', () {
    const plain = Palette(1, 2, 3, 4, 5, 6);
    expect(
      [
        plain.background,
        plain.surface,
        plain.ink,
        plain.muted,
        plain.accent,
        plain.onAccent,
      ],
      [1, 2, 3, 4, 5, 6],
    );
  });

  test('recoloring keeps the skin of the family', () {
    const colors = Palette.light;
    final themed = ArcaneTheme.neubrutalism.recolor(
      'Custom',
      colors: colors,
      darkColors: Palette.dark,
    );
    expect(themed.name, 'Custom');
    expect(themed.colors, same(colors));
    expect(themed.darkColors, same(Palette.dark));
    expect(themed.controls, same(ArcaneTheme.neubrutalism.controls));
    expect(themed.fonts, same(ArcaneTheme.neubrutalism.fonts));
    expect(themed.radii, same(ArcaneTheme.neubrutalism.radii));
    expect(themed.motion, same(ArcaneTheme.neubrutalism.motion));
    expect(themed.headingSize, ArcaneTheme.neubrutalism.headingSize);
    expect(themed.elevation, ArcaneTheme.neubrutalism.elevation);
  });

  test('slabs of Neubrutalism keep an outline in each mode', () {
    for (final bool dark in <bool>[false, true]) {
      final ThemePalette palette = ArcaneTheme.neubrutalism
          .preferences(dark: dark)
          .colors
          .roles!;
      expect(palette.slabLine(palette.primary), 0xff000000);
      expect(palette.slabLine(palette.card), palette.border);
      expect(
        contrastRatio(palette.border, palette.background),
        greaterThanOrEqualTo(3),
      );
    }
  });

  test('a seed can name its own ink, card, muted and field colors', () {
    final palette = PaletteGenerator.generate(
      const ThemeSeed(
        primary: 0xff000080,
        foreground: 0xff101010,
        card: 0xffc0c0c0,
        muted: 0xffd0d0d0,
        input: 0xffffffff,
      ),
    );
    expect(palette.foreground, 0xff101010);
    expect(palette.cardForeground, 0xff101010);
    expect(palette.card, 0xffc0c0c0);
    expect(palette.popover, 0xffc0c0c0);
    expect(palette.muted, 0xffd0d0d0);
    expect(palette.input, 0xffffffff);
    expect(
      contrastRatio(palette.mutedForeground, palette.card),
      greaterThanOrEqualTo(4.5),
    );
  });
}
