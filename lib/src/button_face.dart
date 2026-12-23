part of '../arcane_ui_theme.dart';

/// The families that draw controls. A theme that names none gets [arcane].
enum ButtonStyleId {
  arcane(_arcaneFonts),
  ascii(_asciiFonts),
  minimalism(_minimalismFonts),
  win95(_win95Fonts),
  neon(_neonFonts),
  shadcn(_shadcnFonts),
  neucomic(_neuComicFonts),
  neubrutalism(_neubrutalismFonts),
  knowledgeBase(_knowledgeBaseFonts),
  studio(_studioFonts);

  /// Typefaces of the family, for themes that name none of their own.
  final FontConfig fonts;
  const ButtonStyleId(this.fonts);
}

/// Controls in the Ascii observatory use tighter spacing than page buttons.
enum AsciiAction {
  instrument,
  compactInstrument,
  step,
  compactStep,
  compactHero,
  effect,
  compactCopy,
  compactReset,
}

/// Paint metrics in logical pixels. A renderer can expand the hit region
/// independently of the face, and grow the face if the label wraps.
class ButtonFace {
  final ButtonStyleId style;
  final ButtonVariant variant;
  final String font;

  /// Type size of the label. [iconSize] is the glyph beside or in place of it.
  final double size, iconSize;

  /// Icon buttons are square: [minWidth] equals [height] and [paddingX] is 0.
  final double height, minWidth, paddingX, gap;
  final double lineHeight, tracking, radius, borderWidth;
  final int weight,
      ink,
      fill,
      border,
      hoverFill,
      hoverBorder,
      hoverInk,
      heldFill,
      heldInk;
  final int shadowColor;
  final double gapCh;

  /// Hairline engraved inside the edge of a printed block. 0 for none.
  final int inlay;
  final double shadowOffset, hoverShadowOffset;

  /// How far the color sits right and below its key line, as in a print that
  /// slipped out of register. It snaps back under the pointer.
  final double slip;
  final bool underline, hoverUnderline;

  const ButtonFace._(
    this.style,
    this.variant, {
    required this.font,
    required this.size,
    required this.iconSize,
    required this.weight,
    required this.height,
    required this.paddingX,
    required this.lineHeight,
    required this.ink,
    this.minWidth = 0,
    this.gap = 8,
    this.gapCh = .7,
    this.fill = 0,
    this.border = 0,
    this.borderWidth = 1,
    this.tracking = 0,
    this.radius = 0,
    int? hoverFill,
    int? hoverBorder,
    int? hoverInk,
    int? heldFill,
    int? heldInk,
    this.shadowColor = 0,
    this.inlay = 0,
    this.shadowOffset = 0,
    double? hoverShadowOffset,
    this.slip = 0,
    this.underline = false,
    bool? hoverUnderline,
  }) : hoverFill = hoverFill ?? fill,
       hoverBorder = hoverBorder ?? border,
       hoverInk = hoverInk ?? ink,
       heldFill = heldFill ?? hoverFill ?? fill,
       heldInk = heldInk ?? hoverInk ?? ink,
       hoverShadowOffset = hoverShadowOffset ?? shadowOffset,
       hoverUnderline = hoverUnderline ?? underline;

  bool get ghost => variant == ButtonVariant.ghost;
  bool get link => variant == ButtonVariant.link;

  /// Neither a frame nor a fill at rest.
  bool get quiet => ghost || link;
  bool get terminal => style == ButtonStyleId.ascii;
  bool get classic => style == ButtonStyleId.win95;
  bool get comic => style == ButtonStyleId.neucomic;
  bool get brutal => style == ButtonStyleId.neubrutalism;
  bool get shadcn => style == ButtonStyleId.shadcn;
  bool get book => style == ButtonStyleId.knowledgeBase;
  bool get arcane => style == ButtonStyleId.arcane;
  bool get studio => style == ButtonStyleId.studio;
}

typedef _Scale = ({
  double height,
  double inset,
  double text,
  double line,
  double icon,
});

typedef _Tone = ({int fill, int ink, int hover});

extension StylesheetButtons on ArcaneTheme {
  /// The skin of a button. Every variant and size resolves while the theme
  /// carries color roles. High contrast replaces the palette and
  /// deliberately bypasses the skin. A [drawn] button holds a picture that
  /// keeps its own colors.
  ButtonFace? buttonFace(
    ButtonVariant variant,
    ButtonSize size, {
    AsciiAction? asciiAction,
    bool compactMotion = false,
    bool familyTab = false,
    bool drawn = false,
  }) {
    final p = colors.roles;
    if (p == null) return null;
    return switch (controls.buttonStyle) {
      ButtonStyleId.ascii => _asciiButton(p, variant, size, asciiAction),
      ButtonStyleId.minimalism => _minimalismButton(
        p,
        variant,
        size,
        compactMotion: compactMotion,
        familyTab: familyTab,
      ),
      ButtonStyleId.win95 => _win95Button(p, variant, size),
      ButtonStyleId.neon => _neonButton(p, variant, size),
      ButtonStyleId.shadcn => _shadcnButton(p, variant, size),
      ButtonStyleId.neucomic => _neuComicButton(p, variant, size, drawn),
      ButtonStyleId.neubrutalism => _neubrutalismButton(p, variant, size),
      ButtonStyleId.knowledgeBase => _knowledgeBaseButton(p, variant, size),
      ButtonStyleId.arcane => _arcaneButton(p, variant, size),
      ButtonStyleId.studio => _studioButton(p, variant, size),
    };
  }

  String get _controlFont => typefaces.controlOrSans;

  static int _alpha(int color, double factor) =>
      ((color >>> 24) * factor).round() << 24 | (color & 0xffffff);

  static int _blend(int over, int under, double amount) =>
      PaletteGenerator.blendColors(over, under, amount);

  /// A fill moved away from its [ink], so an active label gains contrast.
  static int _press(int fill, int ink, [double amount = .14]) => _blend(
    contrastRatio(ink, 0xffffffff) > contrastRatio(ink, 0xff000000)
        ? 0xffffffff
        : 0xff000000,
    fill,
    amount,
  );

  /// A darker [fill], as far as [amount] and as its [ink] still reads.
  static int _dip(int fill, int ink, double amount) {
    for (double step = amount; step > 0; step -= .02) {
      final int dark = PaletteGenerator.darken(fill, step);
      if (contrastRatio(ink, dark) >= 4.5) return dark;
    }
    return fill;
  }

  static _Tone _tone(ThemePalette p, ButtonVariant variant) =>
      switch (variant) {
        ButtonVariant.destructive => (
          fill: p.destructive,
          ink: p.destructiveForeground,
          hover: p.destructiveHover,
        ),
        ButtonVariant.success => (
          fill: p.success,
          ink: p.successForeground,
          hover: p.successHover,
        ),
        ButtonVariant.warning => (
          fill: p.warning,
          ink: p.warningForeground,
          hover: p.warningHover,
        ),
        ButtonVariant.info => (
          fill: p.info,
          ink: p.infoForeground,
          hover: p.infoHover,
        ),
        ButtonVariant.secondary => (
          fill: p.secondary,
          ink: p.secondaryForeground,
          hover: _press(p.secondary, p.secondaryForeground, .07),
        ),
        _ => (
          fill: p.primary,
          ink: p.primaryForeground,
          hover: _press(p.primary, p.primaryForeground, .07),
        ),
      };

  ButtonFace _asciiButton(
    ThemePalette p,
    ButtonVariant variant,
    ButtonSize size,
    AsciiAction? action,
  ) {
    // Bracketed labels sit on one text row. The others draw a frame that
    // needs a row above and below the label.
    final bracketed = switch (variant) {
      ButtonVariant.secondary ||
      ButtonVariant.ghost ||
      ButtonVariant.link => true,
      _ => false,
    };
    final (double text, double inset, double gap) = switch (action) {
      AsciiAction.instrument => (14, 5.6, .7),
      AsciiAction.compactInstrument => (14.4, 3.2, .2),
      AsciiAction.step => (16, 6.4, .25),
      AsciiAction.compactStep => (14.4, 3.2, .2),
      AsciiAction.effect => (14.4, 3.9, .25),
      AsciiAction.compactCopy => (14, 9.1, .7),
      AsciiAction.compactReset => (14, 3.5, .7),
      AsciiAction.compactHero => (14.4, 10.4, .45),
      // Running text keeps the edge of the column it sits in.
      null when variant == ButtonVariant.link => (
        size.pick(14.4, 16, 17.6),
        0,
        .7,
      ),
      null => switch (size) {
        ButtonSize.sm => (14.4, bracketed ? 8 : 17.34, .7),
        ButtonSize.md => (16, bracketed ? 10.4 : 23.11875, .7),
        ButtonSize.lg => (17.6, bracketed ? 12 : 31.79, .7),
        ButtonSize.iconSm => (14.4, 0, .2),
        ButtonSize.iconMd => (16, 0, .2),
        ButtonSize.iconLg => (17.6, 0, .2),
      },
    };
    final double height = switch (size) {
      ButtonSize.sm => 44,
      ButtonSize.md => bracketed ? 44 : 52,
      ButtonSize.lg => bracketed ? 52 : 60,
      ButtonSize.iconSm => 36,
      ButtonSize.iconMd => 44,
      ButtonSize.iconLg => 52,
    };
    final ink = switch (variant) {
      ButtonVariant.secondary || ButtonVariant.ghost => p.foreground,
      ButtonVariant.destructive => p.destructive,
      ButtonVariant.success => p.success,
      ButtonVariant.warning => p.warning,
      ButtonVariant.info => p.info,
      _ => p.primary,
    };
    final status = switch (variant) {
      ButtonVariant.destructive ||
      ButtonVariant.success ||
      ButtonVariant.warning ||
      ButtonVariant.info => true,
      _ => false,
    };
    return ButtonFace._(
      ButtonStyleId.ascii,
      variant,
      font: _controlFont,
      size: text,
      iconSize: size.pick(14, 16, 18),
      weight: 600,
      height: height,
      minWidth: size.isIcon ? height : 0,
      lineHeight: text * 1.35,
      paddingX: inset,
      gapCh: gap,
      borderWidth: 0,
      ink: ink,
      hoverInk: status ? p.foreground : p.secondaryForeground,
      heldInk: status ? ink : p.success,
      underline: variant == ButtonVariant.link,
    );
  }

  ButtonFace _minimalismButton(
    ThemePalette p,
    ButtonVariant variant,
    ButtonSize size, {
    required bool compactMotion,
    required bool familyTab,
  }) {
    final _Scale scale = switch (size) {
      ButtonSize.sm => (height: 32, inset: 12, text: 12, line: 18, icon: 14),
      ButtonSize.md => (height: 36, inset: 16, text: 13, line: 20, icon: 16),
      ButtonSize.lg => (height: 40, inset: 24, text: 15, line: 22, icon: 18),
      ButtonSize.iconSm => (height: 32, inset: 0, text: 12, line: 18, icon: 16),
      ButtonSize.iconMd => (height: 36, inset: 0, text: 13, line: 20, icon: 16),
      ButtonSize.iconLg => (height: 40, inset: 0, text: 15, line: 22, icon: 20),
    };
    final height = familyTab ? 44.0 : scale.height;
    final colors = _paper(p, variant);
    return ButtonFace._(
      ButtonStyleId.minimalism,
      variant,
      font: _controlFont,
      size: scale.text,
      iconSize: scale.icon,
      weight: 500,
      height: height,
      minWidth: size.isIcon ? height : 0,
      lineHeight: scale.line,
      paddingX: compactMotion
          ? 8
          : variant == ButtonVariant.link
          ? 0
          : scale.inset,
      tracking: scale.text * -.015,
      fill: colors.fill,
      ink: colors.ink,
      border: colors.border,
      hoverFill: colors.hoverFill,
      hoverInk: colors.hoverInk,
      heldFill: colors.heldFill,
      heldInk: colors.heldInk,
      underline: variant == ButtonVariant.link,
    );
  }

  /// Ink on paper. A framed button swaps its ink and paper under the pointer,
  /// so solid buttons open up and outlined ones fill in.
  static ({
    int fill,
    int ink,
    int border,
    int hoverFill,
    int hoverInk,
    int heldFill,
    int heldInk,
  })
  _paper(ThemePalette p, ButtonVariant variant) {
    final int held = _blend(p.foreground, p.accent, .12);
    switch (variant) {
      case ButtonVariant.primary:
        return (
          fill: p.primary,
          ink: p.primaryForeground,
          border: p.primary,
          hoverFill: p.card,
          hoverInk: p.foreground,
          heldFill: p.accentHover,
          heldInk: p.foreground,
        );
      case ButtonVariant.destructive:
        return (
          fill: p.destructive,
          ink: p.destructiveForeground,
          border: p.destructive,
          hoverFill: p.card,
          hoverInk: p.destructive,
          heldFill: p.destructiveContainer,
          heldInk: p.destructive,
        );
      case ButtonVariant.outline:
        return (
          fill: 0,
          ink: p.foreground,
          border: p.foreground,
          hoverFill: p.primary,
          hoverInk: p.primaryForeground,
          heldFill: _press(p.primary, p.primaryForeground, .24),
          heldInk: p.primaryForeground,
        );
      case ButtonVariant.secondary:
        return (
          fill: p.secondary,
          ink: p.foreground,
          border: p.input,
          hoverFill: p.accentHover,
          hoverInk: p.foreground,
          heldFill: _blend(p.foreground, p.accentHover, .14),
          heldInk: p.foreground,
        );
      case ButtonVariant.ghost:
      case ButtonVariant.link:
        return (
          fill: 0,
          ink: p.foreground,
          border: 0,
          hoverFill: p.accent,
          hoverInk: p.accentForeground,
          heldFill: held,
          heldInk: p.accentForeground,
        );
      case ButtonVariant.success:
      case ButtonVariant.warning:
      case ButtonVariant.info:
        final tone = _tone(p, variant);
        return (
          fill: 0,
          ink: tone.fill,
          border: tone.fill,
          hoverFill: tone.fill,
          hoverInk: tone.ink,
          heldFill: _press(tone.fill, tone.ink, .24),
          heldInk: tone.ink,
        );
    }
  }

  ButtonFace _shadcnButton(
    ThemePalette p,
    ButtonVariant variant,
    ButtonSize size,
  ) {
    final _Scale scale = switch (size) {
      ButtonSize.sm => (height: 32, inset: 12, text: 14, line: 20, icon: 16),
      ButtonSize.md => (height: 36, inset: 16, text: 14, line: 20, icon: 16),
      ButtonSize.lg => (height: 40, inset: 24, text: 14, line: 20, icon: 16),
      ButtonSize.iconSm => (height: 32, inset: 0, text: 14, line: 20, icon: 16),
      ButtonSize.iconMd => (height: 36, inset: 0, text: 14, line: 20, icon: 16),
      ButtonSize.iconLg => (height: 40, inset: 0, text: 14, line: 20, icon: 18),
    };
    final colors = _shadcnColors(p, variant);
    return ButtonFace._(
      ButtonStyleId.shadcn,
      variant,
      font: _controlFont,
      size: scale.text,
      iconSize: scale.icon,
      weight: 500,
      height: scale.height,
      minWidth: size.isIcon ? scale.height : 0,
      lineHeight: scale.line,
      // A link starts where the text around it does.
      paddingX: variant == ButtonVariant.link ? 0 : scale.inset,
      gap: size == ButtonSize.sm ? 6 : 8,
      radius: _controlCorner(radii),
      fill: colors.fill,
      ink: colors.ink,
      border: colors.border,
      hoverFill: colors.hoverFill,
      hoverInk: colors.hoverInk,
      heldFill: colors.heldFill,
      heldInk: colors.heldInk,
      underline: variant == ButtonVariant.link,
    );
  }

  /// Solid fills lighten under the pointer and settle when held. Frames and
  /// quiet buttons fill with the accent instead.
  static ({
    int fill,
    int ink,
    int border,
    int hoverFill,
    int? hoverInk,
    int heldFill,
    int? heldInk,
  })
  _shadcnColors(ThemePalette p, ButtonVariant variant) {
    final dark = p.isDark;
    switch (variant) {
      case ButtonVariant.outline:
        return (
          fill: dark ? _alpha(p.input, .3) : p.background,
          ink: p.foreground,
          border: p.input,
          hoverFill: dark ? _alpha(p.input, .6) : p.accent,
          hoverInk: p.accentForeground,
          heldFill: dark ? p.input : p.accentHover,
          heldInk: null,
        );
      case ButtonVariant.ghost:
        return (
          fill: 0,
          ink: p.foreground,
          border: 0,
          hoverFill: p.accent,
          hoverInk: p.accentForeground,
          heldFill: p.accentHover,
          heldInk: null,
        );
      case ButtonVariant.link:
        return (
          fill: 0,
          ink: p.primary,
          border: 0,
          hoverFill: 0,
          hoverInk: _blend(p.background, p.primary, .2),
          heldFill: 0,
          heldInk: p.mutedForeground,
        );
      case ButtonVariant.primary || ButtonVariant.secondary:
        final tone = _tone(p, variant);
        final secondary = variant == ButtonVariant.secondary;
        return (
          fill: tone.fill,
          ink: tone.ink,
          border: 0,
          hoverFill: secondary
              ? _blend(p.foreground, tone.fill, .05)
              : _blend(p.background, tone.fill, .14),
          hoverInk: null,
          heldFill: secondary
              ? _blend(p.foreground, tone.fill, .11)
              : _blend(p.background, tone.fill, .24),
          heldInk: null,
        );
      default:
        final tone = _tone(p, variant);
        return (
          fill: tone.fill,
          ink: tone.ink,
          border: 0,
          hoverFill: tone.hover,
          hoverInk: null,
          heldFill: _press(tone.hover, tone.ink),
          heldInk: null,
        );
    }
  }

  ButtonFace _win95Button(
    ThemePalette p,
    ButtonVariant variant,
    ButtonSize size,
  ) {
    final _Scale scale = switch (size) {
      ButtonSize.sm => (height: 24, inset: 8, text: 14, line: 16, icon: 16),
      ButtonSize.md => (height: 28, inset: 12, text: 14, line: 16, icon: 16),
      ButtonSize.lg => (height: 34, inset: 18, text: 14, line: 16, icon: 16),
      ButtonSize.iconSm => (height: 24, inset: 0, text: 14, line: 16, icon: 16),
      ButtonSize.iconMd => (height: 28, inset: 0, text: 14, line: 16, icon: 16),
      ButtonSize.iconLg => (height: 34, inset: 0, text: 14, line: 16, icon: 24),
    };
    // The default push button and the dangerous one add a ring outside the
    // bevel. Labels carry every other meaning, as the faces stay silver.
    final int? ring = switch (variant) {
      ButtonVariant.primary => 0xff000000,
      ButtonVariant.destructive => p.destructive,
      _ => null,
    };
    final bool link = variant == ButtonVariant.link;
    final bool quiet = link || variant == ButtonVariant.ghost;
    return ButtonFace._(
      ButtonStyleId.win95,
      variant,
      font: _controlFont,
      size: scale.text,
      iconSize: scale.icon,
      weight: variant == ButtonVariant.destructive ? 700 : 400,
      height: scale.height,
      minWidth: size.isIcon
          ? scale.height
          : quiet
          ? 0
          : size.pick(0, 76, 92),
      lineHeight: scale.line,
      paddingX: size.isIcon
          ? 0
          : link
          ? 4
          : scale.inset - (ring == null ? 0 : 1),
      gap: 6,
      borderWidth: ring == null ? 0 : 1,
      border: ring ?? 0,
      fill: link ? 0 : p.card,
      ink: switch (variant) {
        ButtonVariant.destructive => p.destructive,
        ButtonVariant.success => p.success,
        ButtonVariant.warning => p.warning,
        ButtonVariant.info => p.info,
        ButtonVariant.link => p.isDark ? p.accent : p.primary,
        _ => p.foreground,
      },
      hoverFill: link ? 0 : _blend(0xffffffff, p.card, p.isDark ? .07 : .3),
      hoverInk: link ? p.foreground : null,
      heldFill: link ? 0 : p.card,
      heldInk: link ? p.destructive : null,
      underline: link,
    );
  }

  ButtonFace _neonButton(
    ThemePalette p,
    ButtonVariant variant,
    ButtonSize size,
  ) {
    final _Scale scale = switch (size) {
      ButtonSize.sm => (height: 32, inset: 12, text: 13, line: 16, icon: 14),
      ButtonSize.md => (height: 40, inset: 16, text: 14, line: 17.5, icon: 16),
      ButtonSize.lg => (height: 48, inset: 22, text: 16, line: 20, icon: 18),
      ButtonSize.iconSm => (height: 32, inset: 0, text: 13, line: 16, icon: 16),
      ButtonSize.iconMd => (height: 40, inset: 0, text: 14, line: 18, icon: 18),
      ButtonSize.iconLg => (height: 48, inset: 0, text: 16, line: 20, icon: 20),
    };
    final int line = colors.markerInk(p.input);
    final tint = _alpha(p.ring, .12);
    // A solid key brightens under the pointer and dims while it is held.
    final (:int fill, :int ink, hover: _) = _tone(p, variant);
    final lift = p.isDark
        ? _blend(0xffffffff, fill, .3)
        : _blend(ink, fill, .08);
    final (
      int rest,
      int label,
      int border,
      int hoverFill,
      int hoverInk,
      int hoverBorder,
    ) = switch (variant) {
      ButtonVariant.outline => (
        0,
        p.ring,
        _blend(p.ring, line, .6),
        tint,
        p.ring,
        p.ring,
      ),
      ButtonVariant.ghost => (0, p.foreground, 0, tint, p.ring, 0),
      ButtonVariant.link => (0, p.ring, 0, 0, p.foreground, 0),
      ButtonVariant.secondary => (
        fill,
        ink,
        line,
        _blend(p.ring, fill, .1),
        ink,
        p.ring,
      ),
      _ => (fill, ink, fill, lift, ink, lift),
    };
    return ButtonFace._(
      ButtonStyleId.neon,
      variant,
      font: _controlFont,
      size: scale.text,
      iconSize: scale.icon,
      weight: 600,
      height: scale.height,
      minWidth: size.isIcon ? scale.height : 0,
      lineHeight: scale.line,
      paddingX: variant == ButtonVariant.link && !size.isIcon ? 2 : scale.inset,
      radius: radii?.sm ?? 4,
      fill: rest,
      ink: label,
      border: border,
      hoverFill: hoverFill,
      hoverInk: hoverInk,
      hoverBorder: hoverBorder,
      heldFill: switch (variant) {
        ButtonVariant.outline ||
        ButtonVariant.ghost => _alpha(p.ring, p.isDark ? .18 : .22),
        ButtonVariant.link => 0,
        ButtonVariant.secondary => _blend(p.ring, fill, .2),
        _ => _blend(0xff000000, fill, .15),
      },
      heldInk: switch (variant) {
        ButtonVariant.link => p.mutedForeground,
        ButtonVariant.outline || ButtonVariant.ghost => p.primary,
        _ => null,
      },
      underline: variant == ButtonVariant.link,
    );
  }

  ButtonFace _neuComicButton(
    ThemePalette p,
    ButtonVariant variant,
    ButtonSize size,
    bool drawn,
  ) {
    final _Scale scale = switch (size) {
      ButtonSize.sm => (height: 36, inset: 13, text: 14, line: 18, icon: 15),
      ButtonSize.md => (height: 42, inset: 18, text: 15, line: 20, icon: 18),
      ButtonSize.lg => (height: 50, inset: 24, text: 18, line: 23, icon: 20),
      ButtonSize.iconSm => (height: 36, inset: 0, text: 14, line: 18, icon: 17),
      ButtonSize.iconMd => (height: 42, inset: 0, text: 15, line: 20, icon: 20),
      ButtonSize.iconLg => (height: 50, inset: 0, text: 18, line: 23, icon: 24),
    };
    final print = ComicPrint(p);
    final quiet =
        variant == ButtonVariant.ghost || variant == ButtonVariant.link;
    final paper =
        quiet ||
        variant == ButtonVariant.secondary ||
        variant == ButtonVariant.outline;
    final _Tone tone = _tone(p, variant);
    return ButtonFace._(
      ButtonStyleId.neucomic,
      variant,
      font: _controlFont,
      size: scale.text,
      iconSize: scale.icon,
      weight: 700,
      height: scale.height,
      minWidth: size.isIcon ? scale.height : 0,
      lineHeight: scale.line,
      paddingX: variant == ButtonVariant.link && !size.isIcon ? 4 : scale.inset,
      tracking: scale.text * .02,
      radius: radii?.sm ?? 2,
      borderWidth: 2,
      border: quiet ? 0 : print.line,
      hoverBorder: variant == ButtonVariant.link ? 0 : print.line,
      fill: switch (variant) {
        ButtonVariant.ghost || ButtonVariant.link => 0,
        ButtonVariant.outline => p.card,
        _ => tone.fill,
      },
      ink: paper ? p.foreground : tone.ink,
      hoverFill: paper
          ? (drawn ? print.hover : print.caption)
          : variant == ButtonVariant.primary && !p.isDark
          ? _dip(tone.fill, tone.ink, .04)
          : tone.hover,
      hoverInk: paper && !drawn ? print.captionInk : null,
      heldFill: !paper
          ? _dip(tone.fill, tone.ink, .24)
          : drawn
          ? _blend(print.caption, print.hover, .25)
          : p.accentHover,
      slip: variant != ButtonVariant.primary
          ? 0
          : size == ButtonSize.lg || size == ButtonSize.iconLg
          ? 4
          : 3,
      underline: variant == ButtonVariant.link,
    );
  }

  ButtonFace _neubrutalismButton(
    ThemePalette p,
    ButtonVariant variant,
    ButtonSize size,
  ) {
    final bool quiet =
        variant == ButtonVariant.ghost || variant == ButtonVariant.link;
    // A framed label shares its height with a field of the same size.
    final _Scale scale = switch (size) {
      ButtonSize.sm => (height: 40, inset: 14, text: 14, line: 20, icon: 16),
      ButtonSize.md => (height: 48, inset: 20, text: 16, line: 22, icon: 18),
      ButtonSize.lg => (height: 58, inset: 28, text: 18, line: 26, icon: 22),
      ButtonSize.iconSm => (height: 36, inset: 0, text: 14, line: 20, icon: 16),
      ButtonSize.iconMd => (height: 44, inset: 0, text: 16, line: 22, icon: 20),
      ButtonSize.iconLg => (height: 52, inset: 0, text: 18, line: 26, icon: 24),
    };
    final double slab = switch (size) {
      _ when quiet => 0,
      ButtonSize.sm || ButtonSize.iconSm => 3,
      ButtonSize.iconMd => 4,
      ButtonSize.md || ButtonSize.iconLg => 5,
      ButtonSize.lg => 6,
    };
    final bool paper =
        quiet ||
        variant == ButtonVariant.secondary ||
        variant == ButtonVariant.outline;
    final _Tone tone = _tone(p, variant);
    final int hover = paper ? p.primary : tone.hover;
    final int hoverInk = paper ? p.primaryForeground : tone.ink;
    return ButtonFace._(
      ButtonStyleId.neubrutalism,
      variant,
      font: _controlFont,
      size: scale.text,
      iconSize: scale.icon,
      weight: 700,
      height: scale.height,
      minWidth: size.isIcon ? scale.height : 0,
      lineHeight: scale.line,
      // A link lines up with the text around it.
      paddingX: variant == ButtonVariant.link ? 0 : scale.inset,
      borderWidth: variant == ButtonVariant.link ? 0 : 3,
      border: quiet
          ? 0
          : paper
          ? p.border
          : p.slabLine(tone.fill),
      fill: switch (variant) {
        _ when quiet => 0,
        ButtonVariant.outline => p.card,
        _ => tone.fill,
      },
      ink: paper ? p.foreground : tone.ink,
      hoverFill: hover,
      hoverInk: hoverInk,
      hoverBorder: p.slabLine(hover),
      heldFill: _press(hover, hoverInk),
      shadowColor: p.border,
      shadowOffset: slab,
      hoverShadowOffset: slab == 0 ? 0 : slab + 2,
      underline: variant == ButtonVariant.link,
    );
  }

  ButtonFace _knowledgeBaseButton(
    ThemePalette p,
    ButtonVariant variant,
    ButtonSize size,
  ) {
    final _Scale scale = switch (size) {
      ButtonSize.sm => (height: 32, inset: 12, text: 14, line: 18, icon: 14),
      ButtonSize.md => (height: 38, inset: 18, text: 15, line: 20, icon: 16),
      ButtonSize.lg => (height: 46, inset: 26, text: 17, line: 24, icon: 18),
      ButtonSize.iconSm => (height: 32, inset: 0, text: 14, line: 18, icon: 16),
      ButtonSize.iconMd => (height: 38, inset: 0, text: 15, line: 20, icon: 18),
      ButtonSize.iconLg => (height: 46, inset: 0, text: 17, line: 24, icon: 22),
    };
    final (
      :int fill,
      :int ink,
      :int border,
      :int hoverFill,
      :int hoverInk,
      :int hoverBorder,
    ) = switch (variant) {
      ButtonVariant.primary => (
        fill: p.primary,
        ink: p.primaryForeground,
        border: p.primary,
        hoverFill: _blend(p.primary, p.foreground, .8),
        hoverInk: p.primaryForeground,
        hoverBorder: p.foreground,
      ),
      ButtonVariant.secondary => (
        fill: p.secondary,
        ink: p.secondaryForeground,
        border: p.input,
        hoverFill: p.accent,
        hoverInk: p.accentForeground,
        hoverBorder: p.primary,
      ),
      ButtonVariant.outline => (
        fill: p.card,
        ink: p.primary,
        border: p.primary,
        hoverFill: p.accent,
        hoverInk: p.accentForeground,
        hoverBorder: p.primary,
      ),
      ButtonVariant.ghost => (
        fill: 0,
        ink: p.foreground,
        border: 0,
        hoverFill: p.muted,
        hoverInk: p.primary,
        hoverBorder: p.border,
      ),
      ButtonVariant.link => (
        fill: 0,
        ink: p.primary,
        border: 0,
        hoverFill: 0,
        hoverInk: p.foreground,
        hoverBorder: 0,
      ),
      _ when p.isDark => (
        fill: _blend(_tone(p, variant).fill, p.card, .16),
        ink: _tone(p, variant).fill,
        border: _tone(p, variant).fill,
        hoverFill: _blend(_tone(p, variant).fill, p.card, .28),
        hoverInk: _tone(p, variant).hover,
        hoverBorder: _tone(p, variant).hover,
      ),
      _ => (
        fill: _tone(p, variant).fill,
        ink: _tone(p, variant).ink,
        border: _tone(p, variant).fill,
        hoverFill: _tone(p, variant).hover,
        hoverInk: _tone(p, variant).ink,
        hoverBorder: p.foreground,
      ),
    };
    final block = switch (variant) {
      ButtonVariant.secondary ||
      ButtonVariant.outline ||
      ButtonVariant.ghost ||
      ButtonVariant.link => false,
      _ => true,
    };
    return ButtonFace._(
      ButtonStyleId.knowledgeBase,
      variant,
      font: _controlFont,
      size: scale.text,
      iconSize: scale.icon,
      weight: 600,
      height: scale.height,
      minWidth: size.isIcon ? scale.height : 0,
      lineHeight: scale.line,
      paddingX: variant == ButtonVariant.link && !size.isIcon ? 2 : scale.inset,
      radius: radii?.sm ?? 0,
      inlay: block ? _blend(ink, fill, .45) : 0,
      fill: fill,
      ink: ink,
      border: border,
      hoverFill: hoverFill,
      hoverInk: hoverInk,
      hoverBorder: hoverBorder,
      heldFill: variant == ButtonVariant.link ? 0 : _press(hoverFill, hoverInk),
      heldInk: variant == ButtonVariant.link ? p.mutedForeground : null,
      underline: variant == ButtonVariant.link,
      hoverUnderline: variant == ButtonVariant.link,
    );
  }
}
