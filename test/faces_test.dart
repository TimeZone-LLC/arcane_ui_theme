import 'package:arcane_ui_theme/arcane_ui_theme.dart';
import 'package:test/test.dart';

/// Paint [color] over an opaque [under], as a renderer does.
int over(int color, int under) =>
    PaletteGenerator.blendColors(color, under, (color >>> 24) / 255);

const List<ButtonSize> _labels = [ButtonSize.sm, ButtonSize.md, ButtonSize.lg];
const List<ButtonSize> _icons = [
  ButtonSize.iconSm,
  ButtonSize.iconMd,
  ButtonSize.iconLg,
];

void main() {
  for (final preset in ArcaneTheme.presets) {
    for (final dark in [false, true]) {
      final theme = preset.preferences(dark: dark);
      final roles = theme.colors.roles!;
      final surfaces = [roles.background, roles.card];

      group('${preset.name} ${dark ? 'dark' : 'light'}', () {
        test('draws every button variant at every size', () {
          for (final variant in ButtonVariant.values) {
            for (final size in ButtonSize.values) {
              final face = theme.buttonFace(variant, size);
              final reason = '${variant.name} ${size.name}';
              expect(face, isNotNull, reason: reason);
              expect(face!.variant, variant, reason: reason);
              expect(face.style, theme.controls.buttonStyle);
              expect(face.height, greaterThanOrEqualTo(24), reason: reason);
              expect(face.size, greaterThanOrEqualTo(12), reason: reason);
              expect(face.iconSize, greaterThanOrEqualTo(12), reason: reason);
            }
          }
        });

        test('keeps label and icon sizes in ascending order', () {
          for (final variant in ButtonVariant.values) {
            for (final sizes in [_labels, _icons]) {
              final faces = [
                for (final size in sizes) theme.buttonFace(variant, size)!,
              ];
              expect(faces[0].height, lessThanOrEqualTo(faces[1].height));
              expect(faces[1].height, lessThanOrEqualTo(faces[2].height));
              expect(faces[0].height, lessThan(faces[2].height));
              expect(faces[0].iconSize, lessThanOrEqualTo(faces[2].iconSize));
            }
          }
        });

        test('makes icon buttons square', () {
          for (final variant in ButtonVariant.values) {
            for (final size in _icons) {
              final face = theme.buttonFace(variant, size)!;
              expect(face.minWidth, face.height);
              expect(face.paddingX, 0);
            }
          }
        });

        test('keeps labels readable at rest, on hover and while held', () {
          for (final variant in ButtonVariant.values) {
            for (final size in ButtonSize.values) {
              final face = theme.buttonFace(variant, size)!;
              for (final surface in surfaces) {
                final fill = over(face.fill, surface);
                final hover = over(face.hoverFill, surface);
                final reason =
                    '${variant.name} ${size.name} on '
                    '${surface.toRadixString(16)}';
                expect(
                  contrastRatio(face.ink, fill),
                  greaterThanOrEqualTo(4.5),
                  reason: reason,
                );
                expect(
                  contrastRatio(face.hoverInk, hover),
                  greaterThanOrEqualTo(4.5),
                  reason: '$reason hover',
                );
                expect(
                  contrastRatio(face.heldInk, over(face.heldFill, surface)),
                  greaterThanOrEqualTo(4.5),
                  reason: '$reason held',
                );
              }
            }
          }
        });

        test('answers the pointer and a press with a visible change', () {
          for (final variant in ButtonVariant.values) {
            for (final size in ButtonSize.values) {
              final face = theme.buttonFace(variant, size)!;
              final reason = '${variant.name} ${size.name}';
              final hover = (
                face.hoverFill,
                face.hoverInk,
                face.hoverShadowOffset,
                face.hoverUnderline,
              );
              expect(
                hover,
                isNot((face.fill, face.ink, face.shadowOffset, face.underline)),
                reason: reason,
              );
              // Win95 presses in by turning its bevel around.
              if (face.classic && !face.link) continue;
              expect(
                (face.heldFill, face.heldInk, 0.0, face.hoverUnderline),
                isNot(hover),
                reason: '$reason held',
              );
            }
          }
        });

        test('tells links and dangerous actions apart from other actions', () {
          final primary = theme.buttonFace(
            ButtonVariant.primary,
            ButtonSize.md,
          )!;
          final destructive = theme.buttonFace(
            ButtonVariant.destructive,
            ButtonSize.md,
          )!;
          final link = theme.buttonFace(ButtonVariant.link, ButtonSize.md)!;
          expect((
            destructive.fill,
            destructive.ink,
            destructive.border,
          ), isNot((primary.fill, primary.ink, primary.border)));
          expect(link.underline || link.hoverUnderline, isTrue);
          expect(link.fill, 0);
        });

        test('draws every field shape at every size', () {
          for (final size in ButtonSize.values) {
            for (final (multiline, select) in [
              (false, false),
              (true, false),
              (false, true),
            ]) {
              final face = theme.fieldFace(
                size,
                multiline: multiline,
                select: select,
              );
              expect(face, isNotNull);
              for (final surface in surfaces) {
                final fill = over(face!.fill, surface);
                expect(
                  contrastRatio(face.ink, fill),
                  greaterThanOrEqualTo(4.5),
                );
                expect(
                  contrastRatio(face.hint, fill),
                  greaterThanOrEqualTo(4.5),
                  reason: 'hint on ${fill.toRadixString(16)}',
                );
                if (face.borderWidth == 0) continue;
                final edge = over(face.border, surface);
                expect(
                  contrastRatio(edge, fill) >= 3 ||
                      contrastRatio(edge, surface) >= 3,
                  isTrue,
                  reason:
                      'edge ${edge.toRadixString(16)} between '
                      '${fill.toRadixString(16)} and '
                      '${surface.toRadixString(16)}',
                );
              }
            }
          }
        });

        test('sizes prose and data tables', () {
          expect(TableFace.resolve(theme), isNotNull);
          expect(TableFace.resolve(theme, data: true), isNotNull);
        });
      });
    }

    test('${preset.name} leaves its skin in high contrast', () {
      final theme = preset.preferences(highContrast: true);
      expect(theme.buttonFace(ButtonVariant.primary, ButtonSize.md), isNull);
      expect(theme.fieldFace(ButtonSize.md), isNull);
    });
  }

  test('Neon presses an empty button deeper than it hovers', () {
    for (final dark in [false, true]) {
      final theme = ArcaneTheme.neon.preferences(dark: dark);
      final page = theme.colors.background;
      double step(int fill) => contrastRatio(over(fill, page), page);
      for (final variant in [ButtonVariant.outline, ButtonVariant.ghost]) {
        final face = theme.buttonFace(variant, ButtonSize.md)!;
        expect(step(face.hoverFill), greaterThan(1.1));
        expect(
          step(face.heldFill) / step(face.hoverFill),
          greaterThan(1.1),
          reason: '${variant.name} ${dark ? 'dark' : 'light'}',
        );
        // A row holds quiet words of its own beside the label.
        for (final under in [page, theme.colors.roles!.card]) {
          for (final ink in [
            face.heldInk,
            theme.colors.roles!.mutedForeground,
          ]) {
            expect(
              contrastRatio(ink, over(face.heldFill, under)),
              greaterThanOrEqualTo(4.5),
            );
          }
        }
      }
    }
  });

  test('Knowledge base engraves its solid blocks and rules its fields', () {
    for (final dark in [false, true]) {
      final theme = ArcaneTheme.knowledgeBase.preferences(dark: dark);
      ButtonFace face(ButtonVariant variant) =>
          theme.buttonFace(variant, ButtonSize.md)!;
      for (final variant in [
        ButtonVariant.primary,
        ButtonVariant.destructive,
        ButtonVariant.success,
      ]) {
        final button = face(variant);
        expect(button.inlay, isNot(0), reason: variant.name);
        expect(button.inlay, isNot(button.fill), reason: variant.name);
        expect(button.radius, 0);
      }
      for (final variant in [
        ButtonVariant.secondary,
        ButtonVariant.outline,
        ButtonVariant.ghost,
        ButtonVariant.link,
      ]) {
        expect(face(variant).inlay, 0, reason: variant.name);
      }
      final field = theme.fieldFace(ButtonSize.md)!;
      expect(field.baseRule, 2);
      expect(field.borderWidth, 1);
      expect(field.descriptionItalic, isTrue);
    }
    final other = ArcaneTheme.shadcn;
    expect(other.buttonFace(ButtonVariant.primary, ButtonSize.md)!.inlay, 0);
    final field = other.fieldFace(ButtonSize.md)!;
    expect(field.baseRule, field.borderWidth);
    expect(field.descriptionItalic, isFalse);
  });

  test('faces use the typefaces of the theme', () {
    final theme = ArcaneTheme(
      'Own type',
      columns: ArcaneTheme.grid,
      colors: ArcaneTheme.shadcn.colors,
      controls: ArcaneTheme.shadcn.controls,
      fonts: const FontConfig(sans: 'Lora', heading: null),
    );
    expect(
      theme.buttonFace(ButtonVariant.primary, ButtonSize.md)!.font,
      'Lora',
    );
    expect(theme.fieldFace(ButtonSize.md)!.font, 'Lora');
  });

  test('every Neubrutalism field rises on its shadow with the focus', () {
    for (final (bool multiline, bool select) in [
      (false, false),
      (true, false),
      (false, true),
    ]) {
      final FieldFace face = ArcaneTheme.neubrutalism.fieldFace(
        ButtonSize.md,
        multiline: multiline,
        select: select,
      )!;
      expect((face.shadowOffset, face.focusShadowOffset), (3, 5));
    }
  });
}
