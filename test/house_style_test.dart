import 'package:arcane_ui_theme/arcane_ui_theme.dart';
import 'package:test/test.dart';

const Palette _paper = Palette(
  0xfff3ead8,
  0xfffffaf0,
  0xff2b2115,
  0xff6d5c45,
  0xff8a3b12,
  0xffffffff,
);
const Palette _night = Palette(
  0xff101418,
  0xff1a2026,
  0xfff0f4f8,
  0xffa9b4c0,
  0xff7fd1c7,
  0xff06201d,
);

const ArcaneTheme _custom = ArcaneTheme(
  'Harbor',
  columns: ArcaneTheme.grid,
  colors: _paper,
  darkColors: _night,
  radius: 6,
  controls: ControlConfig(
    heightSm: 28,
    heightMd: 34,
    heightLg: 46,
    paddingX: 10,
    fontSize: 15,
    labelGap: 5,
  ),
);

void main() {
  group('a theme without a control style', () {
    test('takes the arcane family', () {
      const ArcaneTheme bare = ArcaneTheme('Bare', columns: ArcaneTheme.grid);
      expect(bare.controls.buttonStyle, ButtonStyleId.arcane);
      expect(_custom.controls.buttonStyle, ButtonStyleId.arcane);
      for (final ArcaneTheme theme in <ArcaneTheme>[bare, _custom]) {
        for (final bool dark in <bool>[false, true]) {
          final ArcaneTheme effective = theme.preferences(dark: dark);
          for (final ButtonVariant variant in ButtonVariant.values) {
            for (final ButtonSize size in ButtonSize.values) {
              expect(effective.buttonFace(variant, size), isNotNull);
              expect(effective.fieldFace(size), isNotNull);
            }
          }
          expect(TableFace.resolve(effective), isNotNull);
        }
      }
    });

    test('keeps its own heights, padding, type and corners', () {
      final List<ButtonFace> faces = <ButtonFace>[
        for (final ButtonSize size in <ButtonSize>[
          ButtonSize.sm,
          ButtonSize.md,
          ButtonSize.lg,
        ])
          _custom.buttonFace(ButtonVariant.primary, size)!,
      ];
      expect(faces.map((ButtonFace face) => face.height), <double>[28, 34, 46]);
      expect(faces[1].size, 15);
      expect(faces[1].radius, 6);
      final FieldFace field = _custom.fieldFace(ButtonSize.md)!;
      expect(field.height, 34);
      expect(field.fontSize, 15);
      expect(field.paddingX, 10);
      expect(field.labelGap, 5);
      expect(field.radius, 6);
    });

    test('takes one radius for its corners, unlike most families', () {
      RadiusConfig corners(ButtonStyleId style) => ArcaneTheme(
        'Corners',
        columns: ArcaneTheme.grid,
        radius: 10,
        controls: ControlConfig(buttonStyle: style),
      ).corners;
      final RadiusConfig house = corners(ButtonStyleId.arcane);
      expect((house.xs, house.sm, house.md), (5, 10, 10));
      final RadiusConfig dense = corners(ButtonStyleId.studio);
      expect((dense.xs, dense.sm, dense.md), (5, 10, 10));
      final RadiusConfig named = corners(ButtonStyleId.shadcn);
      expect((named.xs, named.sm, named.md), (4, 6, 8));
    });

    test('lies flat until it asks for elevation', () {
      ButtonFace primary(double elevation) => ArcaneTheme(
        'Raised',
        columns: ArcaneTheme.grid,
        elevation: elevation,
      ).buttonFace(ButtonVariant.primary, ButtonSize.md)!;
      expect(primary(0).shadowOffset, 0);
      expect(primary(3).shadowOffset, greaterThan(0));
    });

    test('names one typeface or takes those of the family', () {
      const ArcaneTheme own = ArcaneTheme(
        'Own',
        columns: ArcaneTheme.grid,
        font: 'Lora',
      );
      expect(own.font, 'Lora');
      expect(own.typefaces.sans, 'Lora');
      expect(
        own.buttonFace(ButtonVariant.primary, ButtonSize.md)!.font,
        'Lora',
      );
      expect(_custom.font, ButtonStyleId.arcane.fonts.sans);
    });
  });

  group('six palette colors', () {
    for (final (String name, Palette palette, bool dark)
        in <(String, Palette, bool)>[
          ('paper', _paper, false),
          ('night', _night, true),
          ('default light', Palette.light, false),
          ('default dark', Palette.dark, true),
        ]) {
      test('fill in the roles of $name', () {
        final ThemePalette p = palette.roles!;
        expect(p, same(palette.roles));
        expect(p.isDark, dark);
        expect(p.background, palette.background);
        expect(p.card, palette.surface);
        expect(p.foreground, palette.ink);
        expect(p.primary, palette.accent);
        expect(p.primaryForeground, palette.onAccent);
        for (final (String label, int ink, int fill) in <(String, int, int)>[
          ('muted page', p.mutedForeground, p.background),
          ('muted card', p.mutedForeground, p.card),
          ('muted fill', p.mutedForeground, p.muted),
          ('secondary', p.secondaryForeground, p.secondary),
          ('accent', p.accentForeground, p.accent),
          ('destructive', p.destructiveForeground, p.destructive),
          ('destructive text', p.destructive, p.card),
          ('success', p.successForeground, p.success),
          ('success text', p.success, p.card),
          ('warning', p.warningForeground, p.warning),
          ('warning text', p.warning, p.card),
          ('info', p.infoForeground, p.info),
          ('info text', p.info, p.card),
        ]) {
          expect(
            contrastRatio(ink, fill),
            greaterThanOrEqualTo(4.5),
            reason: label,
          );
        }
        for (final int surface in <int>[p.background, p.card]) {
          expect(contrastRatio(p.input, surface), greaterThanOrEqualTo(3));
          expect(contrastRatio(p.ring, surface), greaterThanOrEqualTo(3));
        }
      });
    }

    test('show their accent as a mark on every surface', () {
      for (final int accent in <int>[
        0xffffcf39,
        0xffcfe8ff,
        0xffffffff,
        0xff8a3b12,
        0xff101418,
      ]) {
        for (final Palette base in <Palette>[_paper, _night]) {
          final ThemePalette p = Palette(
            base.background,
            base.surface,
            base.ink,
            base.muted,
            accent,
            0xff101010,
          ).roles!;
          for (final int surface in <int>[p.background, p.card, p.accent]) {
            expect(
              contrastRatio(p.mark, surface),
              greaterThanOrEqualTo(3),
              reason: '${accent.toRadixString(16)} on $surface',
            );
          }
        }
      }
      for (final Palette palette in <Palette>[
        ArcaneTheme.arcane.colors,
        ArcaneTheme.arcane.darkColors,
      ]) {
        expect(palette.roles!.mark, palette.roles!.primary);
      }
    });

    test('keep the border of the surface style', () {
      ArcaneTheme framed(SurfaceStyle style) => ArcaneTheme(
        'Framed',
        columns: ArcaneTheme.grid,
        surfaceStyle: style,
        colors: _paper,
      );
      expect(framed(SurfaceStyle.bold).borderColor, _paper.ink);
      expect(framed(SurfaceStyle.glow).borderColor, _paper.accent);
    });
  });

  test('high contrast sets a faint color in plain ink', () {
    final Palette contrast = _custom.preferences(highContrast: true).colors;
    final int faint = contrast.fill(ButtonVariant.success);
    expect(contrast.textInk(faint), contrast.ink);
    expect(contrast.textInk(contrast.accent), contrast.accent);
    expect(_custom.darkColors.textInk(faint), isNot(_custom.darkColors.ink));
  });

  test('high contrast leaves every skin, whatever its palette', () {
    final ArcaneTheme own = ArcaneTheme(
      'Own contrast',
      columns: ArcaneTheme.grid,
      highContrastColors: Palette.fromThemePalette(_paper.roles!),
    );
    for (final ArcaneTheme theme in <ArcaneTheme>[
      ...ArcaneTheme.presets,
      _custom,
      own,
    ]) {
      final ArcaneTheme contrast = theme.preferences(highContrast: true);
      expect(contrast.colors.roles, isNull, reason: theme.name);
      expect(contrast.buttonFace(ButtonVariant.primary, ButtonSize.md), isNull);
      expect(contrast.fieldFace(ButtonSize.md), isNull);
    }
    expect(
      own.preferences(highContrast: true).colors.background,
      _paper.background,
    );
    expect(
      _custom.preferences(highContrast: true).colors,
      same(Palette.contrast),
    );
  });
}
