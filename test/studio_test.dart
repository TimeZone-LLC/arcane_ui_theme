import 'package:arcane_ui_theme/arcane_ui_theme.dart';
import 'package:test/test.dart';

const List<ButtonVariant> _filled = <ButtonVariant>[
  ButtonVariant.primary,
  ButtonVariant.destructive,
  ButtonVariant.success,
  ButtonVariant.warning,
  ButtonVariant.info,
];

/// The family under another set of measures.
const ArcaneTheme _bench = ArcaneTheme(
  'Bench',
  columns: ArcaneTheme.grid,
  radius: 2,
  controls: ControlConfig(
    heightSm: 26,
    heightMd: 32,
    heightLg: 40,
    paddingX: 12,
    fontSize: 15,
    labelGap: 6,
    buttonStyle: ButtonStyleId.studio,
  ),
);

void main() {
  for (final bool dark in <bool>[false, true]) {
    final ArcaneTheme theme = ArcaneTheme.studio.preferences(dark: dark);
    final ThemePalette p = theme.colors.roles!;
    ButtonFace face(ButtonVariant variant, [ButtonSize size = ButtonSize.md]) =>
        theme.buttonFace(variant, size)!;

    group('Studio ${dark ? 'dark' : 'light'}', () {
      test('draws every control flat, 4 px round and in whole pixels', () {
        for (final ButtonVariant variant in ButtonVariant.values) {
          for (final ButtonSize size in ButtonSize.values) {
            final ButtonFace button = face(variant, size);
            expect(button.studio, isTrue);
            expect(button.shadowOffset, 0);
            expect(button.hoverShadowOffset, 0);
            expect(button.shadowColor, 0);
            expect(button.radius, 4);
            expect(button.borderWidth, button.link ? 0 : 1);
            expect(button.tracking, 0);
            for (final double measure in <double>[
              button.height,
              button.lineHeight,
              button.paddingX,
              button.iconSize,
            ]) {
              expect(measure, measure.roundToDouble());
            }
          }
        }
      });

      test('keeps weight and color for the filled buttons', () {
        for (final ButtonVariant variant in _filled) {
          expect(face(variant).weight, 600, reason: variant.name);
          expect(face(variant).fill, theme.colors.fill(variant));
        }
        for (final ButtonVariant variant in <ButtonVariant>[
          ButtonVariant.secondary,
          ButtonVariant.outline,
          ButtonVariant.ghost,
          ButtonVariant.link,
        ]) {
          expect(face(variant).weight, 400, reason: variant.name);
        }
        expect(face(ButtonVariant.outline).border, p.input);
        expect(face(ButtonVariant.outline).fill, 0);
        expect(face(ButtonVariant.secondary).fill, p.secondary);
      });

      test('sets links in the info role and underlines them on hover', () {
        final ButtonFace link = face(ButtonVariant.link);
        expect((link.ink, link.hoverInk), (p.info, p.infoHover));
        expect(link.heldInk, isNot(anyOf(p.infoHover, p.foreground)));
        expect((link.underline, link.hoverUnderline), (false, true));
        expect((link.paddingX, link.borderWidth), (0, 0));
        expect(theme.colors.accentInk, p.info);
        expect(theme.colors.textInk(p.primary), p.info);
      });

      test('steps further from rest under the pointer and a press', () {
        for (final ButtonVariant variant in <ButtonVariant>[
          ..._filled,
          ButtonVariant.secondary,
        ]) {
          final ButtonFace button = face(variant);
          final double hover = contrastRatio(button.hoverFill, button.fill);
          final double held = contrastRatio(button.heldFill, button.fill);
          expect(hover, greaterThan(1.08), reason: variant.name);
          expect(held, greaterThan(hover), reason: variant.name);
        }
      });

      test('puts fields on the page color inside the field edge', () {
        final FieldFace field = theme.fieldFace(ButtonSize.md)!;
        expect(field.fill, p.background);
        expect(field.border, p.input);
        expect((field.focusBorder, field.ring), (p.ring, p.ring));
        expect(field.shadowOffset, 0);
        expect(field.focusShadowOffset, 0);
        expect(field.digitFont, theme.typefaces.mono);
      });
    });
  }

  test('Studio takes the measures of its preset', () {
    for (final (ButtonSize size, double height, double text, double inset)
        in const <(ButtonSize, double, double, double)>[
          (ButtonSize.sm, 24, 12, 7),
          (ButtonSize.md, 28, 13, 9),
          (ButtonSize.lg, 34, 14, 12),
        ]) {
      final ButtonFace button = ArcaneTheme.studio.buttonFace(
        ButtonVariant.primary,
        size,
      )!;
      expect(
        (button.height, button.size, button.paddingX),
        (height, text, inset),
      );
      expect(ArcaneTheme.studio.fieldFace(size)!.height, height);
    }
    final FieldFace field = ArcaneTheme.studio.fieldFace(ButtonSize.md)!;
    expect((field.fontSize, field.paddingX, field.radius), (13, 7, 4));
    expect((field.labelSize, field.labelGap), (13, 5));
    expect(field.descriptionSize, 12);
    final TableFace table = TableFace.resolve(ArcaneTheme.studio, data: true)!;
    expect((table.headerHeight, table.rowHeight), (28, 28));
    expect((table.headerSize, table.inset), (12, 9));
  });

  test('another theme in the family brings its own measures', () {
    final ButtonFace button = _bench.buttonFace(
      ButtonVariant.outline,
      ButtonSize.md,
    )!;
    expect((button.height, button.size, button.gap), (32, 15, 6));
    expect((button.paddingX, button.radius), (12, 2));
    final FieldFace field = _bench.fieldFace(ButtonSize.lg)!;
    expect((field.height, field.fontSize, field.paddingX), (40, 15, 10));
    expect((field.labelGap, field.radius), (6, 2));
    expect(TableFace.resolve(_bench)!.rowHeight, 32);
    expect((_bench.corners.xs, _bench.corners.md), (1, 2));
    expect(_bench.typefaces.sans, 'Inter');
  });
}
