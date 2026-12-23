part of '../arcane_ui_theme.dart';

/// Flat controls for dense screens. Only filled buttons carry weight and
/// color. The measures are those of the theme, as in the house family.
extension _StudioButtons on ArcaneTheme {
  ButtonFace _studioButton(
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
    final bool link = variant == ButtonVariant.link;
    final _StudioPaint paint = _studioPaint(p, variant);
    return ButtonFace._(
      ButtonStyleId.studio,
      variant,
      font: _controlFont,
      size: text,
      iconSize: text + size.pick(2, 3, 4),
      weight: paint.filled ? 600 : 400,
      height: height,
      minWidth: size.isIcon ? height : 0,
      lineHeight: (text * 1.4).roundToDouble(),
      paddingX: size.isIcon || link
          ? 0
          : math.max(2, controls.paddingX + size.pick(-2, 0, 3)),
      gap: controls.labelGap,
      radius: corners.sm,
      borderWidth: link ? 0 : math.max(1, borderWidth),
      fill: paint.fill,
      ink: paint.ink,
      border: paint.border,
      hoverFill: paint.hoverFill,
      hoverInk: paint.hoverInk,
      hoverBorder: paint.filled ? paint.hoverFill : paint.border,
      heldFill: paint.heldFill,
      heldInk: paint.heldInk,
      hoverUnderline: link,
    );
  }

  _StudioPaint _studioPaint(ThemePalette p, ButtonVariant variant) {
    switch (variant) {
      case ButtonVariant.secondary:
        return _studioStep(p.secondary, p.secondaryForeground, (
          hover: StylesheetButtons._blend(p.foreground, p.secondary, .08),
          held: StylesheetButtons._blend(p.foreground, p.secondary, .16),
        ));
      case ButtonVariant.outline:
      case ButtonVariant.ghost:
        return (
          filled: false,
          fill: 0,
          ink: p.foreground,
          border: variant == ButtonVariant.outline ? p.input : 0,
          hoverFill: p.accent,
          hoverInk: p.accentForeground,
          heldFill: p.accentHover,
          heldInk: p.accentForeground,
        );
      case ButtonVariant.link:
        return (
          filled: false,
          fill: 0,
          ink: p.info,
          border: 0,
          hoverFill: 0,
          hoverInk: p.infoHover,
          heldFill: 0,
          heldInk: StylesheetButtons._blend(p.foreground, p.infoHover, .4),
        );
      default:
        final _Tone tone = StylesheetButtons._tone(p, variant);
        // Dark pages swallow a small step of a deep fill.
        final double step = p.isDark && variant == ButtonVariant.primary
            ? .36
            : .16;
        final int hover = variant == ButtonVariant.primary
            ? StylesheetButtons._press(tone.fill, tone.ink, step)
            : tone.hover;
        return _studioStep(tone.fill, tone.ink, (
          hover: hover,
          held: StylesheetButtons._press(hover, tone.ink, .14),
        ), filled: true);
    }
  }

  static _StudioPaint _studioStep(
    int fill,
    int ink,
    ({int hover, int held}) steps, {
    bool filled = false,
  }) => (
    filled: filled,
    fill: fill,
    ink: ink,
    border: fill,
    hoverFill: steps.hover,
    hoverInk: ink,
    heldFill: steps.held,
    heldInk: ink,
  );
}

typedef _StudioPaint = ({
  bool filled,
  int fill,
  int ink,
  int border,
  int hoverFill,
  int hoverInk,
  int heldFill,
  int heldInk,
});
