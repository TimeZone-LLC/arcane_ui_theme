import 'package:arcane_ui_theme/arcane_ui_theme.dart';
import 'package:test/test.dart';

void main() {
  final ArcaneTheme minimalism = ArcaneTheme.presets.singleWhere(
    (preset) => preset.controls.buttonStyle == ButtonStyleId.minimalism,
  );

  test('only Minimalism rules its fields', () {
    for (final preset in ArcaneTheme.presets) {
      final FieldFace? face = preset.fieldFace(ButtonSize.md);
      final bool minimal =
          preset.controls.buttonStyle == ButtonStyleId.minimalism;
      expect(face?.ruled ?? false, minimal, reason: preset.name);
      expect((face?.tick ?? 0) > 0, minimal, reason: preset.name);
    }
  });

  test('sets a Minimalism link flush with the text around it', () {
    double inset(ButtonVariant variant) =>
        minimalism.buttonFace(variant, ButtonSize.md)!.paddingX;
    expect(inset(ButtonVariant.link), 0);
    expect(inset(ButtonVariant.ghost), greaterThan(0));
  });

  for (final dark in [false, true]) {
    final ArcaneTheme theme = minimalism.preferences(dark: dark);
    final ThemePalette roles = theme.colors.roles!;

    group('Minimalism ${dark ? 'dark' : 'light'}', () {
      test('draws a field as a rule that turns to ink on focus', () {
        final FieldFace face = theme.fieldFace(ButtonSize.md)!;
        expect(face.fill, 0);
        expect(face.radius, 0);
        expect(contrastRatio(face.border, roles.background), greaterThan(3));
        expect(face.focusBorder, roles.foreground);
      });

      test('swaps ink and paper of framed buttons under the pointer', () {
        final ButtonFace solid = theme.buttonFace(
          ButtonVariant.primary,
          ButtonSize.md,
        )!;
        expect(solid.fill, roles.primary);
        expect(solid.hoverFill, roles.card);
        expect(solid.hoverInk, roles.foreground);
        expect(solid.border, roles.primary);

        final ButtonFace outline = theme.buttonFace(
          ButtonVariant.outline,
          ButtonSize.md,
        )!;
        expect(outline.fill, 0);
        expect(outline.hoverFill, roles.primary);
        expect(outline.hoverInk, roles.primaryForeground);
      });

      test('keeps the line of a control clear of the paper', () {
        for (final int ground in [roles.background, roles.card]) {
          expect(contrastRatio(roles.input, ground), greaterThan(3));
          expect(
            contrastRatio(roles.mutedForeground, ground),
            greaterThan(4.5),
          );
        }
      });
    });
  }
}
