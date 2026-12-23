part of '../arcane_ui_theme.dart';

typedef _Paint = ({
  int fill,
  int ink,
  int border,
  int hoverFill,
  int hoverInk,
  int hoverBorder,
});

/// The house family. It draws from the metrics, corners, type and palette of
/// the theme, so it also fits a theme that names no family of its own.
extension _ArcaneButtons on ArcaneTheme {
  ButtonFace _arcaneButton(
    ThemePalette p,
    ButtonVariant variant,
    ButtonSize size,
  ) {
    final double height = size.pick(
      controls.heightSm,
      controls.heightMd,
      controls.heightLg,
    );
    final double text = controls.fontSize + size.pick(-1, 0, 1);
    final double inset = controls.paddingX * size.pick(.85, 1.25, 1.6);
    final bool link = variant == ButtonVariant.link;
    final bool raised =
        elevation > 0 && !link && variant != ButtonVariant.ghost;
    final _Paint paint = _arcanePaint(p, variant, raised: raised);
    return ButtonFace._(
      ButtonStyleId.arcane,
      variant,
      font: _controlFont,
      size: text,
      iconSize: text + size.pick(2, 3, 4),
      weight: 600,
      height: height,
      minWidth: size.isIcon ? height : 0,
      lineHeight: text * 1.4,
      paddingX: size.isIcon
          ? 0
          : link
          ? 2
          : inset,
      gap: controls.labelGap,
      radius: corners.sm,
      borderWidth: math.max(1, borderWidth),
      fill: paint.fill,
      ink: paint.ink,
      border: paint.border,
      hoverFill: paint.hoverFill,
      hoverInk: paint.hoverInk,
      hoverBorder: paint.hoverBorder,
      heldFill: switch (variant) {
        ButtonVariant.link => 0,
        ButtonVariant.ghost => p.accentHover,
        _ => StylesheetButtons._press(paint.hoverFill, paint.hoverInk, .1),
      },
      heldInk: switch (variant) {
        ButtonVariant.link => p.mutedForeground,
        ButtonVariant.ghost => p.inkOn(p.accentHover),
        _ => null,
      },
      shadowColor: raised ? paint.border : 0,
      shadowOffset: raised ? 2 : 0,
      underline: link,
    );
  }

  _Paint _arcanePaint(
    ThemePalette p,
    ButtonVariant variant, {
    required bool raised,
  }) {
    switch (variant) {
      case ButtonVariant.secondary:
        final int hover = PaletteGenerator.blendColors(p.primary, p.accent, .1);
        return (
          fill: p.accent,
          ink: p.inkOn(p.accent),
          border: PaletteGenerator.blendColors(p.primary, p.accent, .32),
          hoverFill: hover,
          hoverInk: p.inkOn(hover),
          hoverBorder: p.primary,
        );
      case ButtonVariant.outline:
        return (
          fill: p.card,
          ink: p.cardForeground,
          border: p.input,
          hoverFill: p.secondary,
          hoverInk: p.inkOn(p.secondary),
          hoverBorder: p.primary,
        );
      case ButtonVariant.ghost:
        return (
          fill: 0,
          ink: p.foreground,
          border: 0,
          hoverFill: p.accent,
          hoverInk: p.inkOn(p.accent),
          hoverBorder: 0,
        );
      case ButtonVariant.link:
        return (
          fill: 0,
          ink: colors.textInk(p.primary),
          border: 0,
          hoverFill: 0,
          hoverInk: p.foreground,
          hoverBorder: 0,
        );
      default:
        final _Tone tone = StylesheetButtons._tone(p, variant);
        final int hover = StylesheetButtons._press(tone.fill, tone.ink, .1);
        final int lip = PaletteGenerator.blendColors(0xff000000, tone.fill, .3);
        return (
          fill: tone.fill,
          ink: tone.ink,
          border: raised ? lip : tone.fill,
          hoverFill: hover,
          hoverInk: tone.ink,
          hoverBorder: raised ? lip : hover,
        );
    }
  }
}
