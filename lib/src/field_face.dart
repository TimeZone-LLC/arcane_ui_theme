part of '../arcane_ui_theme.dart';

/// Shadcn rounds a control halfway between the rows of a menu and the panels
/// that hold them, so each corner follows the one around it.
double _controlCorner(RadiusConfig? radii) =>
    ((radii?.sm ?? 6) + (radii?.md ?? 10)) / 2;

/// Typography and spacing for a stylesheet field's fixed label. All values
/// are logical pixels, including the absolute height of one line of text.
typedef FieldLabelMetrics = ({double size, double lineHeight, double gap});

/// Field metrics from the original stylesheets. Heights describe the visible
/// control. Hosts can keep a larger touch target and expand for scaled text.
class FieldFace {
  final ButtonStyleId style;
  final ThemePalette palette;
  final FontConfig fonts;
  final RadiusConfig? radii;
  final ButtonSize size;
  final bool multiline, select, scenePicker;
  final FieldLabelMetrics? labelMetrics;
  final ArcaneTheme _theme;
  const FieldFace._(
    this.style,
    this.palette,
    this.fonts,
    this.radii,
    this.size,
    this.multiline,
    this.select,
    this.scenePicker,
    this.labelMetrics,
    this._theme,
  );

  bool get ascii => style == ButtonStyleId.ascii;
  bool get minimal => style == ButtonStyleId.minimalism;
  bool get classic => style == ButtonStyleId.win95;
  bool get shadcn => style == ButtonStyleId.shadcn;
  bool get neon => style == ButtonStyleId.neon;
  bool get comic => style == ButtonStyleId.neucomic;
  bool get brutal => style == ButtonStyleId.neubrutalism;
  bool get book => style == ButtonStyleId.knowledgeBase;
  bool get arcane => style == ButtonStyleId.arcane;
  bool get studio => style == ButtonStyleId.studio;
  bool get _dark => palette.isDark;

  String get font => minimal ? fonts.controlOrSans : fonts.sans;
  String get labelFont =>
      comic || brutal || minimal ? fonts.controlOrSans : fonts.sans;

  /// The field is a rule to write on. A short upright closes each end of it
  /// in place of a frame.
  bool get ruled => minimal;

  /// Height of the upright at each end of the rule.
  double get tick => ruled ? 7 : 0;

  double get fontSize {
    if (scenePicker && size == ButtonSize.sm) return 13.6;
    return switch (style) {
      ButtonStyleId.ascii => 16,
      ButtonStyleId.minimalism => 14,
      ButtonStyleId.win95 => 14,
      ButtonStyleId.neon => 15,
      ButtonStyleId.shadcn => 14,
      ButtonStyleId.neucomic => 16,
      ButtonStyleId.neubrutalism => 16,
      ButtonStyleId.knowledgeBase => 16,
      ButtonStyleId.arcane => _theme.controls.fontSize,
      ButtonStyleId.studio => _studioText,
    };
  }

  double get lineHeight {
    if (scenePicker) return fontSize * 1.55;
    return switch (style) {
      ButtonStyleId.ascii => 24,
      ButtonStyleId.minimalism => 20,
      ButtonStyleId.win95 => multiline ? 18 : 16,
      ButtonStyleId.neon => multiline ? 24 : 22,
      ButtonStyleId.shadcn => 20,
      ButtonStyleId.neucomic => 24,
      ButtonStyleId.neubrutalism => multiline ? 26 : 24,
      ButtonStyleId.knowledgeBase => multiline ? 26 : 24,
      ButtonStyleId.arcane => fontSize * (multiline ? 1.6 : 1.5),
      ButtonStyleId.studio => _studioLine,
    };
  }

  int get weight => switch (style) {
    ButtonStyleId.ascii => 400,
    ButtonStyleId.minimalism => 400,
    ButtonStyleId.win95 => 400,
    ButtonStyleId.neon => 400,
    ButtonStyleId.shadcn => 400,
    ButtonStyleId.neucomic => 500,
    ButtonStyleId.neubrutalism => select ? 600 : 500,
    ButtonStyleId.knowledgeBase => 400,
    ButtonStyleId.arcane => 400,
    ButtonStyleId.studio => 400,
  };

  double get height {
    if (multiline) return 0;
    if (scenePicker) return 44;
    final double base = switch (style) {
      ButtonStyleId.ascii => 52,
      ButtonStyleId.minimalism => 36.0,
      ButtonStyleId.win95 => 28.0,
      ButtonStyleId.neon => 40.0,
      ButtonStyleId.shadcn => 36.0,
      ButtonStyleId.neucomic => select ? 44.0 : 46.0,
      ButtonStyleId.neubrutalism => 48.0,
      ButtonStyleId.knowledgeBase => 38.0,
      ButtonStyleId.arcane => _theme.controls.heightMd,
      ButtonStyleId.studio => _theme.controls.heightMd,
    };
    if (arcane || studio) {
      return size.pick(
        _theme.controls.heightSm,
        base,
        _theme.controls.heightLg,
      );
    }
    return base +
        (brutal ? size.pick(-8, 0, 10) : size.pick(-4, 0, classic ? 6 : 8));
  }

  /// Intrinsic width of a single-line editor next to an action.
  double get groupedWidth => switch (style) {
    ButtonStyleId.ascii => 246.5625,
    ButtonStyleId.minimalism => 200,
    ButtonStyleId.win95 => 167,
    ButtonStyleId.neon => 154,
    ButtonStyleId.shadcn => 154,
    ButtonStyleId.neucomic => 204,
    ButtonStyleId.neubrutalism => 175,
    ButtonStyleId.knowledgeBase => 190,
    ButtonStyleId.arcane => 196,
    ButtonStyleId.studio => 180,
  };

  // Indexed verification inputs have their own pitch, independent of the
  // width and padding of a normal text editor.
  double get digitWidth => switch (style) {
    ButtonStyleId.ascii => 24,
    ButtonStyleId.minimalism => 32,
    ButtonStyleId.win95 => 28,
    ButtonStyleId.neon => 40,
    ButtonStyleId.shadcn => 36,
    ButtonStyleId.neucomic => 52,
    ButtonStyleId.neubrutalism => 52,
    ButtonStyleId.knowledgeBase => 38,
    ButtonStyleId.arcane => _theme.controls.heightMd,
    ButtonStyleId.studio => _theme.controls.heightMd,
  };
  double get digitHeight => switch (style) {
    ButtonStyleId.ascii => 44,
    ButtonStyleId.minimalism => 44,
    ButtonStyleId.win95 => 32,
    ButtonStyleId.neon => 48,
    ButtonStyleId.shadcn => 36,
    ButtonStyleId.neucomic => 52,
    ButtonStyleId.neubrutalism => 52,
    ButtonStyleId.knowledgeBase => 46,
    ButtonStyleId.arcane => _theme.controls.heightLg,
    ButtonStyleId.studio => _theme.controls.heightLg,
  };
  double get digitGap => switch (style) {
    // The digits of a code share one frame.
    ButtonStyleId.ascii => 0,
    ButtonStyleId.minimalism => 8,
    ButtonStyleId.win95 => 4,
    ButtonStyleId.neon => 6,
    ButtonStyleId.shadcn => 8,
    ButtonStyleId.neucomic => 10,
    ButtonStyleId.neubrutalism => 10,
    ButtonStyleId.knowledgeBase => 6,
    ButtonStyleId.arcane => 6,
    ButtonStyleId.studio => 4,
  };
  double get digitSize => switch (style) {
    ButtonStyleId.neubrutalism => 20,
    ButtonStyleId.minimalism => 22,
    ButtonStyleId.neucomic => 22,
    ButtonStyleId.neon => 20,
    ButtonStyleId.knowledgeBase => 20,
    ButtonStyleId.arcane => fontSize + 5,
    ButtonStyleId.studio => _studioText + 2,
    _ => fontSize,
  };
  String get digitFont => brutal || neon || studio
      ? fonts.mono
      : comic
      ? labelFont
      : font;
  int get hintWeight => switch (style) {
    ButtonStyleId.neubrutalism when !multiline => 500,
    ButtonStyleId.neucomic => 400,
    _ => weight,
  };
  int get digitWeight => switch (style) {
    ButtonStyleId.ascii => 400,
    ButtonStyleId.minimalism => 500,
    ButtonStyleId.win95 => 700,
    ButtonStyleId.neon => 700,
    ButtonStyleId.shadcn => 500,
    ButtonStyleId.neucomic => 700,
    ButtonStyleId.neubrutalism => 800,
    ButtonStyleId.knowledgeBase => 600,
    ButtonStyleId.arcane => 600,
    ButtonStyleId.studio => 600,
  };
  int digitFill(bool filled) => switch (style) {
    ButtonStyleId.ascii => 0,
    ButtonStyleId.arcane when filled => palette.secondary,
    ButtonStyleId.neucomic => filled ? ComicPrint(palette).tone : palette.card,
    ButtonStyleId.neubrutalism when filled => palette.primary,
    _ => fill,
  };

  int digitInk(bool filled) => switch (style) {
    ButtonStyleId.ascii => palette.primary,
    ButtonStyleId.neubrutalism when filled => palette.primaryForeground,
    ButtonStyleId.knowledgeBase when filled => palette.primary,
    ButtonStyleId.arcane when filled => palette.inkOn(palette.secondary),
    _ => ink,
  };

  double get paddingX {
    if (scenePicker) return 3.853125;
    return switch (style) {
      // Two cells: the frame and a space.
      ButtonStyleId.ascii => 19.265625,
      ButtonStyleId.minimalism => 8,
      ButtonStyleId.win95 => 6,
      ButtonStyleId.neon => 12,
      ButtonStyleId.shadcn => 12,
      ButtonStyleId.neucomic => 16,
      ButtonStyleId.neubrutalism => 14,
      ButtonStyleId.knowledgeBase => 12,
      ButtonStyleId.arcane => _theme.controls.paddingX,
      ButtonStyleId.studio => _studioInset,
    };
  }

  double get paddingY => switch (style) {
    // The first row of an editor holds the rule of its frame.
    ButtonStyleId.ascii => multiline ? 20 : (height - 24) / 2,
    ButtonStyleId.minimalism => multiline ? 8 : 4,
    ButtonStyleId.win95 => multiline ? 5 : 2,
    ButtonStyleId.neon => multiline || select ? 8 : 0,
    ButtonStyleId.shadcn => multiline ? 8 : 4,
    ButtonStyleId.neucomic => select ? 0 : 10.8,
    ButtonStyleId.neubrutalism => select ? 0 : 10.8,
    ButtonStyleId.knowledgeBase => multiline ? 10 : 6,
    ButtonStyleId.arcane => multiline ? paddingX * .75 : 4,
    ButtonStyleId.studio => _studioPadding,
  };

  // A form field owns its own label and help text, independently of the
  // control it contains.
  double get formLabelSize => switch (style) {
    ButtonStyleId.ascii => 14,
    ButtonStyleId.minimalism => 12,
    ButtonStyleId.win95 => 14,
    ButtonStyleId.neon => 13,
    ButtonStyleId.shadcn => 14,
    ButtonStyleId.neucomic => 14,
    ButtonStyleId.neubrutalism => 14,
    ButtonStyleId.knowledgeBase => 15,
    ButtonStyleId.arcane => fontSize,
    ButtonStyleId.studio => _studioText,
  };
  double get formLabelHeight => comic
      ? 1.4
      : classic
      ? 16 / 14
      : 1.375;
  int get formLabelWeight => switch (style) {
    ButtonStyleId.ascii => 500,
    ButtonStyleId.minimalism => 500,
    ButtonStyleId.win95 => 400,
    ButtonStyleId.neon => 600,
    ButtonStyleId.shadcn => 500,
    ButtonStyleId.neucomic => 700,
    ButtonStyleId.neubrutalism => 700,
    ButtonStyleId.knowledgeBase => 600,
    ButtonStyleId.arcane => 600,
    ButtonStyleId.studio => 400,
  };
  double get descriptionSize => switch (style) {
    ButtonStyleId.ascii => 14,
    ButtonStyleId.minimalism => 13,
    ButtonStyleId.win95 => 14,
    ButtonStyleId.neon => 13,
    ButtonStyleId.shadcn => 13,
    ButtonStyleId.neucomic => 13,
    ButtonStyleId.neubrutalism => 13,
    ButtonStyleId.knowledgeBase => 14,
    ButtonStyleId.arcane => fontSize - 1,
    ButtonStyleId.studio => _studioText - 1,
  };
  int get descriptionWeight => comic
      ? 600
      : brutal
      ? 500
      : 400;
  int get descriptionInk => classic ? ink : palette.mutedForeground;

  double get labelSize {
    if (labelMetrics case final metrics?) return metrics.size;
    return switch (style) {
      ButtonStyleId.ascii => 14,
      ButtonStyleId.minimalism => 12,
      ButtonStyleId.win95 => 14,
      ButtonStyleId.neon => 13,
      ButtonStyleId.shadcn => 14,
      ButtonStyleId.neucomic => 14,
      ButtonStyleId.neubrutalism => 14,
      ButtonStyleId.knowledgeBase => 15,
      ButtonStyleId.arcane => fontSize,
      ButtonStyleId.studio => _studioText,
    };
  }

  double get labelTracking => switch (style) {
    ButtonStyleId.neucomic => .28,
    _ => 0,
  };

  int get labelWeight => switch (style) {
    ButtonStyleId.ascii => 500,
    ButtonStyleId.minimalism => 500,
    ButtonStyleId.win95 => 400,
    ButtonStyleId.neon => 600,
    ButtonStyleId.shadcn => 500,
    ButtonStyleId.neucomic => 700,
    ButtonStyleId.neubrutalism => 700,
    ButtonStyleId.knowledgeBase => 600,
    ButtonStyleId.arcane => 600,
    ButtonStyleId.studio => 400,
  };

  double get labelLineHeight {
    if (labelMetrics case final metrics?) return metrics.lineHeight;
    return switch (style) {
      ButtonStyleId.ascii => 20,
      ButtonStyleId.minimalism => 16,
      ButtonStyleId.win95 => 16,
      ButtonStyleId.neon => 18,
      ButtonStyleId.shadcn => 20,
      ButtonStyleId.neucomic => 19,
      ButtonStyleId.neubrutalism => 20,
      ButtonStyleId.knowledgeBase => 20,
      ButtonStyleId.arcane => fontSize * 1.4,
      ButtonStyleId.studio => (_studioText * 1.4).roundToDouble(),
    };
  }

  double get labelGap {
    if (labelMetrics case final metrics?) return metrics.gap;
    return switch (style) {
      // The frame starts half a cell further down.
      ButtonStyleId.ascii => 2,
      ButtonStyleId.minimalism => 6,
      ButtonStyleId.win95 => 4,
      ButtonStyleId.neon => 6,
      ButtonStyleId.shadcn => 8,
      ButtonStyleId.neucomic => select ? 8 : 10,
      ButtonStyleId.neubrutalism => 8,
      ButtonStyleId.knowledgeBase => 6,
      ButtonStyleId.arcane => _theme.controls.labelGap,
      ButtonStyleId.studio => _theme.controls.labelGap,
    };
  }

  double get radius => switch (style) {
    ButtonStyleId.ascii => 0,
    ButtonStyleId.minimalism => 0,
    ButtonStyleId.win95 => 0,
    ButtonStyleId.neon => radii?.sm ?? 4,
    ButtonStyleId.shadcn => _controlCorner(radii),
    ButtonStyleId.neucomic => radii?.sm ?? 2,
    ButtonStyleId.neubrutalism => 0,
    ButtonStyleId.knowledgeBase => radii?.sm ?? 0,
    ButtonStyleId.arcane => _theme.corners.sm,
    ButtonStyleId.studio => _theme.corners.sm,
  };
  double get borderWidth => switch (style) {
    ButtonStyleId.ascii => 0,
    ButtonStyleId.minimalism => 1,
    ButtonStyleId.win95 => 0,
    ButtonStyleId.neon => 1,
    ButtonStyleId.shadcn => 1,
    ButtonStyleId.neucomic => 2,
    ButtonStyleId.neubrutalism => 3,
    ButtonStyleId.knowledgeBase => 1,
    ButtonStyleId.arcane => math.max(1, _theme.borderWidth),
    ButtonStyleId.studio => math.max(1, _theme.borderWidth),
  };

  /// Weight of the ledger rule the text stands on, frame included.
  double get baseRule => book ? 2 : borderWidth;
  bool get descriptionItalic => book;
  int get ink => scenePicker ? palette.primary : palette.foreground;
  int get hint => classic && !_dark ? 0xff666666 : palette.mutedForeground;
  int get fill => switch (style) {
    ButtonStyleId.ascii => multiline ? 0 : palette.background,
    ButtonStyleId.minimalism => 0,
    ButtonStyleId.win95 => palette.input,
    // A recess in the panel by night, white enamel by day.
    ButtonStyleId.neon =>
      _dark
          ? StylesheetButtons._blend(0xff000000, palette.background, .45)
          : palette.popover,
    ButtonStyleId.shadcn => _dark ? _alpha(palette.input, .3) : 0,
    ButtonStyleId.neucomic => palette.input,
    ButtonStyleId.neubrutalism => palette.input,
    ButtonStyleId.knowledgeBase => palette.popover,
    ButtonStyleId.arcane => palette.card,
    ButtonStyleId.studio => palette.background,
  };

  int get border {
    switch (style) {
      case ButtonStyleId.ascii:
        return 0;
      case ButtonStyleId.minimalism:
        return palette.input;
      case ButtonStyleId.win95:
        return 0;
      case ButtonStyleId.neon:
        return _theme.colors.markerInk(palette.input);
      case ButtonStyleId.shadcn:
        // Mix towards the ink until the outline reads against the page.
        return PaletteGenerator.blendColors(
          palette.input,
          palette.foreground,
          _dark ? .74 : .67,
        );
      case ButtonStyleId.neucomic:
        return palette.border;
      case ButtonStyleId.neubrutalism:
        return palette.border;
      case ButtonStyleId.knowledgeBase:
        return palette.input;
      case ButtonStyleId.arcane:
      case ButtonStyleId.studio:
        return palette.input;
    }
  }

  int get focusBorder => switch (style) {
    ButtonStyleId.minimalism => palette.foreground,
    ButtonStyleId.neon => palette.ring,
    // The gray ring of the buttons is too close to the resting outline.
    ButtonStyleId.shadcn => palette.foreground,
    ButtonStyleId.knowledgeBase => palette.primary,
    ButtonStyleId.arcane => palette.ring,
    ButtonStyleId.studio => palette.ring,
    _ => border,
  };
  int get ring => switch (style) {
    ButtonStyleId.ascii => palette.primary,
    ButtonStyleId.win95 => ink,
    ButtonStyleId.shadcn => palette.mutedForeground,
    _ => palette.ring,
  };
  int get shadowColor => palette.border;
  double get shadowOffset => brutal ? 3 : 0;
  double get focusShadowOffset => brutal ? 5 : 0;
  static int _alpha(int argb, double scale) =>
      (((argb >>> 24) * scale).round() << 24) | (argb & 0xffffff);
}

extension StylesheetFields on ArcaneTheme {
  FieldFace? fieldFace(
    ButtonSize size, {
    bool multiline = false,
    bool select = false,
    bool scenePicker = false,
    FieldLabelMetrics? labelMetrics,
  }) {
    assert(
      labelMetrics == null ||
          (labelMetrics.size.isFinite &&
              labelMetrics.size > 0 &&
              labelMetrics.lineHeight.isFinite &&
              labelMetrics.lineHeight > 0 &&
              labelMetrics.gap.isFinite &&
              labelMetrics.gap >= 0),
    );
    final style = controls.buttonStyle;
    final palette = colors.roles;
    if (palette == null) return null;
    return FieldFace._(
      style,
      palette,
      typefaces,
      radii,
      size,
      multiline,
      select,
      select && style == ButtonStyleId.ascii && scenePicker,
      labelMetrics,
      this,
    );
  }
}
