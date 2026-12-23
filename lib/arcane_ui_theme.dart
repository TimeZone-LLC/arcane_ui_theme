import 'dart:math' as math;

import 'package:arcane_ui_theme/src/palette.dart';

export 'package:arcane_ui_theme/src/palette.dart';

part 'src/arcane_button.dart';
part 'src/button_face.dart';
part 'src/classic_edges.dart';
part 'src/field_face.dart';
part 'src/pixel_type.dart';
part 'src/presets/arcane.dart';
part 'src/presets/ascii.dart';
part 'src/presets/knowledge_base.dart';
part 'src/presets/minimalism.dart';
part 'src/presets/neon.dart';
part 'src/presets/neubrutalism.dart';
part 'src/presets/neucomic.dart';
part 'src/presets/shadcn.dart';
part 'src/presets/studio.dart';
part 'src/presets/win95.dart';
part 'src/studio_button.dart';
part 'src/studio_field.dart';
part 'src/table_face.dart';

enum Brightness { light, dark }

enum ThemeMode {
  system,
  light,
  dark;

  Brightness resolve(Brightness systemBrightness) => switch (this) {
    system => systemBrightness,
    light => Brightness.light,
    dark => Brightness.dark,
  };
}

enum WidthClass {
  compact,
  medium,
  expanded,
  wide;

  static WidthClass at(double width) => switch (width) {
    < 600 => compact,
    < 1024 => medium,
    < 1440 => expanded,
    _ => wide,
  };
}

const viewportWidths = [320, 375, 600, 768, 1024, 1440, 1920];

class Adaptive<T> {
  final T compact;
  final T? medium, expanded, wide;
  const Adaptive({
    required this.compact,
    this.medium,
    this.expanded,
    this.wide,
  });
  T at(double width) => switch (WidthClass.at(width)) {
    WidthClass.compact => compact,
    WidthClass.medium => medium ?? compact,
    WidthClass.expanded => expanded ?? medium ?? compact,
    WidthClass.wide => wide ?? expanded ?? medium ?? compact,
  };
}

enum Easing {
  linear,
  ease,
  easeIn,
  easeOut,
  easeInOut,
  bounce;

  String get css => switch (this) {
    Easing.linear => 'linear',
    Easing.ease => 'ease',
    Easing.easeIn => 'ease-in',
    Easing.easeOut => 'ease-out',
    Easing.easeInOut => 'ease-in-out',
    Easing.bounce => 'cubic-bezier(0.68, -0.55, 0.265, 1.55)',
  };
}

class MotionTiming {
  final Duration duration;
  final Easing easing;
  const MotionTiming(this.duration, [this.easing = Easing.ease]);

  static const none = MotionTiming(Duration.zero, Easing.linear);
}

class MotionConfig {
  final MotionTiming fast, base, slow, slower;
  const MotionConfig({
    this.fast = const MotionTiming(Duration(milliseconds: 100)),
    this.base = const MotionTiming(Duration(milliseconds: 150)),
    this.slow = const MotionTiming(Duration(milliseconds: 200)),
    this.slower = const MotionTiming(Duration(milliseconds: 300)),
  });
  static const none = MotionConfig(
    fast: MotionTiming.none,
    base: MotionTiming.none,
    slow: MotionTiming.none,
    slower: MotionTiming.none,
  );
  Iterable<MotionTiming> get timings => [fast, base, slow, slower];
}

/// Logical dimensions. Hosts also honor the theme's minimum hit area and
/// reserve extra room for text scaling, wrapping and validation messages.
class ControlConfig {
  /// The family that draws the controls. Arcane and Studio take their measures
  /// from the theme, the others bring their own.
  final ButtonStyleId buttonStyle;
  final double heightSm, heightMd, heightLg, paddingX, fontSize, labelGap;
  const ControlConfig({
    this.buttonStyle = ButtonStyleId.arcane,
    this.heightSm = 32,
    this.heightMd = 40,
    this.heightLg = 48,
    this.paddingX = 12,
    this.fontSize = 14,
    this.labelGap = 8,
  });
}

enum ButtonVariant {
  primary,
  secondary,
  outline,
  ghost,
  destructive,
  link,
  success,
  warning,
  info,
}

enum ButtonSize {
  sm,
  md,
  lg,
  iconSm,
  iconMd,
  iconLg;

  static const small = sm,
      medium = md,
      large = lg,
      icon = iconMd,
      iconSmall = iconSm,
      iconMedium = iconMd,
      iconLarge = iconLg;

  bool get isIcon => switch (this) {
    iconSm || iconMd || iconLg => true,
    _ => false,
  };

  T pick<T>(T small, T medium, T large) => switch (this) {
    sm || iconSm => small,
    md || iconMd => medium,
    lg || iconLg => large,
  };
}

class Palette {
  final int? _background, _surface, _ink, _muted, _accent, _onAccent;
  final ThemePalette? _roles;
  final bool _plain;
  const Palette(
    int this._background,
    int this._surface,
    int this._ink,
    int this._muted,
    int this._accent,
    int this._onAccent,
  ) : _roles = null,
      _plain = false;

  const Palette.fromThemePalette(ThemePalette this._roles)
    : _background = null,
      _surface = null,
      _ink = null,
      _muted = null,
      _accent = null,
      _onAccent = null,
      _plain = false;

  const Palette._contrast(
    this._background,
    this._surface,
    this._ink,
    this._muted,
    this._accent,
    this._onAccent, [
    this._roles,
  ]) : _plain = true;

  int get background => _background ?? _roles!.background;
  int get surface => _surface ?? _roles!.card;
  int get ink => _ink ?? _roles!.foreground;
  int get muted => _muted ?? _roles!.mutedForeground;
  int get accent => _accent ?? _roles!.primary;
  int get onAccent => _onAccent ?? _roles!.primaryForeground;

  static final Expando<ThemePalette> _derived = Expando<ThemePalette>();

  /// The colors behind the control skins. Six colors fill in the rest. A
  /// high-contrast palette has none, so its controls keep plain fills and
  /// strong outlines.
  ThemePalette? get roles => _plain
      ? null
      : _roles ??
            (_derived[this] ??= PaletteGenerator.fromColors(
              background: background,
              surface: surface,
              ink: ink,
              muted: muted,
              accent: accent,
              onAccent: onAccent,
            ));

  ThemePalette? get _tones => _roles ?? roles;

  Palette get _forContrast => _plain
      ? this
      : Palette._contrast(
          _background,
          _surface,
          _ink,
          _muted,
          _accent,
          _onAccent,
          _roles,
        );

  factory Palette.fromSeed(ThemeSeed seed) =>
      Palette.fromThemePalette(PaletteGenerator.generate(seed));

  int get focusRing {
    final color = _tones?.ring;
    return color != null &&
            contrastRatio(color, surface) >= 3 &&
            contrastRatio(color, background) >= 3
        ? color
        : ink;
  }

  static const light = Palette(
    0xfff5f6f8,
    0xffffffff,
    0xff18181b,
    0xff52525b,
    0xff202024,
    0xffffffff,
  );
  static const dark = Palette(
    0xff101114,
    0xff1b1c21,
    0xfffafafa,
    0xffb5b7c1,
    0xfffafafa,
    0xff18181b,
  );
  static const contrast = Palette._contrast(
    0xff000000,
    0xff000000,
    0xffffffff,
    0xffffffff,
    0xffffff00,
    0xff000000,
  );

  /// A color used for a filled button may disappear as text on a card. It keeps
  /// its hue and moves towards the ink until it reads, on a muted fill too.
  /// High contrast goes straight to the ink.
  int textInk(int preferred) {
    if (_tones?.textInks[preferred] case final int named) return named;
    return switch (roles) {
      final ThemePalette roles => PaletteGenerator.readableTone(preferred, [
        surface,
        background,
        roles.muted,
      ], fallback: ink),
      null => _surfaceContrast(preferred) >= 4.5 ? preferred : ink,
    };
  }

  /// The accent as text and links. A primary that only works as a fill gives
  /// way to the accent role where that one reads.
  int get accentInk {
    final int? role = roles?.accent;
    return role != null &&
            _surfaceContrast(accent) < 4.5 &&
            _surfaceContrast(role) >= 4.5
        ? role
        : textInk(accent);
  }

  /// Opaque so a progress bar looks the same on a card or page.
  int get progressTrack => PaletteGenerator.blendColors(muted, surface, .2);

  double _surfaceContrast(int color) =>
      math.min(contrastRatio(color, surface), contrastRatio(color, background));

  double progressContrast(int color) =>
      math.min(contrastRatio(color, progressTrack), _surfaceContrast(color));

  /// Retain the status hue when possible. Explicit widget colors bypass this.
  int progressInk(int preferred) => _indicatorInk(preferred, progressContrast);

  /// Status markers sit on a surface-colored ring or directly on the page.
  int markerInk(int preferred) => _indicatorInk(preferred, _surfaceContrast);

  int _indicatorInk(int preferred, double Function(int) contrast) {
    if (contrast(preferred) >= 3) return preferred;
    for (var step = 1; step < 10; step++) {
      final candidate = PaletteGenerator.blendColors(ink, preferred, step / 10);
      if (contrast(candidate) >= 3) return candidate;
    }
    return ink;
  }

  int fill(ButtonVariant variant) => switch (variant) {
    ButtonVariant.destructive => _tones?.destructive ?? 0xffb91c1c,
    ButtonVariant.success => _tones?.success ?? 0xff166534,
    ButtonVariant.warning => _tones?.warning ?? 0xff92400e,
    ButtonVariant.info => _tones?.info ?? 0xff1d4ed8,
    ButtonVariant.primary => accent,
    ButtonVariant.secondary => _tones?.secondary ?? surface,
    _ => surface,
  };
  int foreground(ButtonVariant variant) => switch (variant) {
    ButtonVariant.primary => onAccent,
    ButtonVariant.secondary => _tones?.secondaryForeground ?? ink,
    ButtonVariant.destructive => _tones?.destructiveForeground ?? 0xffffffff,
    ButtonVariant.warning => _tones?.warningForeground ?? 0xffffffff,
    ButtonVariant.info => _tones?.infoForeground ?? 0xffffffff,
    ButtonVariant.success => _tones?.successForeground ?? 0xffffffff,
    _ => ink,
  };
}

extension on int {
  int withAlpha(int alpha) => (this & 0xffffff) | (alpha << 24);
}

enum SurfaceStyle { outlined, plain, terminal, glow, bold, classic, paper }

class ThemeIcons {
  final String expand, collapse;
  final double size;
  const ThemeIcons({this.expand = '⌄', this.collapse = '⌃', this.size = 18});
}

/// Names identify families installed or bundled on each host. Keep CSS lists,
/// font URLs and native asset registration in the application hosts.
class FontConfig {
  final String sans, mono;

  /// Display titles use [heading]. Buttons, tabs, menus and field labels use
  /// [control]. Both follow [sans] when omitted.
  final String? heading, control;

  const FontConfig({
    this.sans = 'Inter',
    this.heading,
    this.control,
    this.mono = 'Hack',
  });

  const FontConfig.system()
    : sans = 'sans-serif',
      heading = null,
      control = null,
      mono = 'monospace';

  String get headingOrSans => heading ?? sans;
  String get controlOrSans => control ?? sans;
  FontConfig copyWith({
    String? sans,
    String? heading,
    String? control,
    String? mono,
  }) => FontConfig(
    sans: sans ?? this.sans,
    heading: heading ?? this.heading,
    control: control ?? this.control,
    mono: mono ?? this.mono,
  );
}

/// Corner radii in logical pixels. A square corner always stays square.
class RadiusConfig {
  final double xs, sm, md;
  const RadiusConfig({this.xs = 4, this.sm = 6, this.md = 8});
  const RadiusConfig.uniform(double value)
    : this(xs: value, sm: value, md: value);
  const RadiusConfig.dense() : this(xs: 2, sm: 4, md: 4);
  const RadiusConfig.compact() : this(xs: 2, sm: 4, md: 6);
  const RadiusConfig.sharp() : this.uniform(0);
}

/// Position of the optional title and metadata relative to gallery media.
enum ArcaneGalleryCaptionPlacement { hidden, aboveMedia, belowMedia }

class ArcaneTheme {
  final ArcaneGalleryCaptionPlacement galleryCaptionPlacement;
  final SurfaceStyle surfaceStyle;
  final ThemeIcons icons;
  final String name;
  final String? _font;
  final FontConfig? fonts;
  final RadiusConfig? radii;
  final ControlConfig controls;
  final MotionConfig? motion;
  final double _radius;

  String get font => typefaces.sans;

  /// The theme's own typefaces, or those of its control family when it names
  /// none.
  FontConfig get typefaces =>
      fonts ?? controls.buttonStyle.fonts.copyWith(sans: _font);
  double get radius => radii?.md ?? _radius;

  /// The corners of marks, controls and panels. In the Arcane and Studio
  /// families a single [radius] rounds both controls and panels.
  RadiusConfig get corners =>
      radii ??
      switch (controls.buttonStyle) {
        ButtonStyleId.arcane || ButtonStyleId.studio => RadiusConfig(
          xs: _radius / 2,
          sm: _radius,
          md: _radius,
        ),
        _ => const RadiusConfig(),
      };
  final Palette colors, darkColors, highContrastColors;
  final double gap, elevation, bodySize, headingSize, targetSize;
  final Duration duration;
  final Easing easing;
  final Adaptive<int> columns;
  final Adaptive<double> inset;
  final bool reducedMotion;
  const ArcaneTheme(
    this.name, {
    required this.columns,
    this.surfaceStyle = SurfaceStyle.outlined,
    this.galleryCaptionPlacement = ArcaneGalleryCaptionPlacement.hidden,
    this.icons = const ThemeIcons(),
    this.inset = const Adaptive(compact: 16, medium: 28, expanded: 40),
    this.colors = Palette.light,
    this.darkColors = Palette.dark,
    this.highContrastColors = Palette.contrast,
    this._font,
    this._radius = 12,
    this.fonts,
    this.radii,
    this.controls = const ControlConfig(),
    this.motion,
    this.gap = 12,
    this.elevation = 0,
    this.bodySize = 16,
    this.headingSize = 28,
    this.targetSize = 44,
    this.duration = const Duration(milliseconds: 160),
    this.easing = Easing.easeOut,
    this.reducedMotion = false,
  });

  /// The same layout, type and control skin with another set of colors.
  ArcaneTheme recolor(
    String name, {
    required Palette colors,
    required Palette darkColors,
  }) => ArcaneTheme(
    name,
    columns: columns,
    surfaceStyle: surfaceStyle,
    galleryCaptionPlacement: galleryCaptionPlacement,
    icons: icons,
    inset: inset,
    colors: colors,
    darkColors: darkColors,
    highContrastColors: highContrastColors,
    font: _font,
    radius: _radius,
    fonts: fonts,
    radii: radii,
    controls: controls,
    motion: motion,
    gap: gap,
    elevation: elevation,
    bodySize: bodySize,
    headingSize: headingSize,
    targetSize: targetSize,
    duration: duration,
    easing: easing,
    reducedMotion: reducedMotion,
  );

  ArcaneTheme preferences({
    bool dark = false,
    bool highContrast = false,
    bool reduceMotion = false,
  }) => ArcaneTheme(
    name,
    columns: columns,
    surfaceStyle: surfaceStyle,
    galleryCaptionPlacement: galleryCaptionPlacement,
    icons: icons,
    inset: inset,
    darkColors: darkColors,
    highContrastColors: highContrastColors,
    colors: highContrast
        ? highContrastColors._forContrast
        : dark
        ? darkColors
        : colors,
    font: _font,
    radius: _radius,
    fonts: fonts,
    radii: radii,
    controls: controls,
    motion: motion,
    gap: gap,
    elevation: elevation,
    bodySize: bodySize,
    headingSize: headingSize,
    targetSize: targetSize,
    duration: reduceMotion || reducedMotion ? Duration.zero : duration,
    easing: easing,
    reducedMotion: reduceMotion || reducedMotion,
  );
  MotionConfig get transitions {
    if (reducedMotion) return MotionConfig.none;
    if (motion != null) return motion!;
    final timing = MotionTiming(duration, easing);
    return MotionConfig(
      fast: timing,
      base: timing,
      slow: timing,
      slower: timing,
    );
  }

  Duration get motionDuration => transitions.base.duration;
  double controlHeight(ButtonSize size) => math.max(
    targetSize,
    size.pick(controls.heightSm, controls.heightMd, controls.heightLg),
  );

  // Both hosts apply these values to the entire perimeter.
  double get borderWidth => switch (surfaceStyle) {
    SurfaceStyle.plain => 0,
    SurfaceStyle.bold => 3,
    SurfaceStyle.classic => 2,
    _ => 1,
  };
  int get borderColor =>
      colors._roles?.border ??
      switch (surfaceStyle) {
        SurfaceStyle.bold || SurfaceStyle.classic => colors.ink,
        SurfaceStyle.terminal => colors.muted,
        SurfaceStyle.glow => colors.accent,
        SurfaceStyle.paper => colors.muted.withAlpha(100),
        _ => colors.muted.withAlpha(89),
      };
  int get shadowColor => switch (surfaceStyle) {
    SurfaceStyle.glow => colors.accent.withAlpha(48),
    SurfaceStyle.classic => colors.muted,
    _ => colors.ink.withAlpha(36),
  };
  double get shadowBlur => switch (surfaceStyle) {
    SurfaceStyle.bold || SurfaceStyle.classic => 0,
    _ => elevation * 2,
  };
  double get shadowSpread => switch (surfaceStyle) {
    SurfaceStyle.bold || SurfaceStyle.classic => elevation / 2,
    _ => 0,
  };

  static const grid = Adaptive(compact: 1, medium: 2, expanded: 3, wide: 4);
  static const ArcaneTheme arcane = _arcane;
  static const ArcaneTheme studio = _studio;
  static const ArcaneTheme shadcn = _shadcn;
  static const ArcaneTheme ascii = _ascii;
  static const ArcaneTheme minimalism = _minimalism;
  static const ArcaneTheme neon = _neon;
  static const ArcaneTheme neubrutalism = _neubrutalism;
  static const ArcaneTheme neuComic = _neuComic;
  static const ArcaneTheme win95 = _win95;
  static const ArcaneTheme knowledgeBase = _knowledgeBase;
  static const List<ArcaneTheme> presets = [
    arcane,
    studio,
    shadcn,
    ascii,
    minimalism,
    neon,
    neubrutalism,
    neuComic,
    win95,
    knowledgeBase,
  ];
}

double contrastRatio(int a, int b) => PaletteGenerator.contrastRatio(a, b);

/// Reject duplicate selector names and validate every effective preference.
List<String> validateThemes(Iterable<ArcaneTheme> themes) {
  final names = <String>{};
  final issues = <String>[];
  for (final theme in themes) {
    if (!names.add(theme.name.trim().toLowerCase())) {
      issues.add('Duplicate theme name ${theme.name}');
    }
    if (ArcaneTheme.presets.any((preset) => identical(preset, theme))) {
      issues.addAll(
        validatePreset(theme).map((issue) => '${theme.name}: $issue'),
      );
    }
    for (final dark in [false, true]) {
      for (final contrast in [false, true]) {
        for (final reduced in [false, true]) {
          final effective = theme.preferences(
            dark: dark,
            highContrast: contrast,
            reduceMotion: reduced,
          );
          final mode = [
            theme.name,
            if (dark) 'dark',
            if (contrast) 'high contrast',
            if (reduced) 'reduced motion',
          ].join(' / ');
          for (final issue in validateTheme(effective).toSet()) {
            issues.add('$mode: $issue');
          }
          if (reduced &&
              effective.transitions.timings.any(
                (timing) => timing.duration != Duration.zero,
              )) {
            issues.add('$mode: expected zero duration');
          }
        }
      }
    }
  }
  if (names.isEmpty) issues.add('Provide at least one theme');
  return issues;
}

/// Parts a preset designs for itself. Themes outside [ArcaneTheme.presets] may
/// leave them out and take the house style.
List<String> validatePreset(ArcaneTheme theme) => [
  if (theme.colors._roles == null) 'Preset is missing light color roles',
  if (theme.darkColors._roles == null) 'Preset is missing dark color roles',
  if (theme.fonts == null) 'Preset is missing its typefaces',
  if (theme.radii == null) 'Preset is missing its corner radii',
  if (theme.motion == null) 'Preset is missing its motion timings',
];

List<String> validateTheme(ArcaneTheme t) {
  final p = t.colors;
  return [
    if ([
      p.background,
      p.surface,
      p.ink,
      p.muted,
      p.accent,
      p.onAccent,
      if (p.roles case final roles?) ...[roles.ring, roles.border, roles.input],
      for (final v in ButtonVariant.values) ...[p.fill(v), p.foreground(v)],
    ].any((value) => value < 0xff000000 || value > 0xffffffff))
      'Palette colors must be opaque ARGB for contrast validation',
    if (t.name.trim().isEmpty || t.font.trim().isEmpty)
      'Provide a theme name and font',
    for (final name in [
      t.font,
      ?t.fonts?.heading,
      ?t.fonts?.control,
      ?t.fonts?.mono,
    ])
      if (name.trim().isEmpty ||
          RegExp(r'''[,;{}"'()\\\x00-\x1f]''').hasMatch(name))
        'Use a single font family name per role',
    if (t.radii case final radii?)
      if ([radii.xs, radii.sm, radii.md].any((r) => !r.isFinite || r < 0))
        'Radii must be finite and nonnegative',
    if ([
      t.targetSize,
      t.bodySize,
      t.headingSize,
      t.gap,
      t.radius,
      t.elevation,
      t.icons.size,
    ].any((n) => !n.isFinite))
      'Non-finite theme dimension',
    if ([
          t.controls.heightSm,
          t.controls.heightMd,
          t.controls.heightLg,
          t.controls.paddingX,
          t.controls.fontSize,
          t.controls.labelGap,
        ].any((n) => !n.isFinite) ||
        t.controls.heightSm <= 0 ||
        t.controls.heightSm > t.controls.heightMd ||
        t.controls.heightMd > t.controls.heightLg ||
        t.controls.paddingX < 0 ||
        t.controls.fontSize < 13 ||
        t.controls.labelGap < 0)
      'Check control heights, padding, type size and label gap',
    for (final w in viewportWidths)
      if (2 * t.controls.paddingX + t.targetSize >
          w - 2 * t.inset.at(w.toDouble()))
        'Insufficient room for control padding at $w',
    if (t.motion?.timings.any((timing) => timing.duration.isNegative) ?? false)
      'Transition durations must be nonnegative',
    if (t.duration.isNegative || t.elevation < 0)
      'Invalid motion duration or elevation',
    if (t.icons.size <= 0 ||
        t.icons.expand.trim().isEmpty ||
        t.icons.collapse.trim().isEmpty)
      'Provide legible expansion indicators',
    if (t.headingSize < t.bodySize) 'Heading size below body size',
    if (t.targetSize < 44 || t.bodySize < 13 || t.gap < 0 || t.radius < 0)
      'Check text, spacing and control size',
    for (final bg in [p.background, p.surface])
      for (final fg in [p.ink, p.muted])
        if (contrastRatio(fg, bg) < 4.5) 'Insufficient text contrast',
    if (p.progressContrast(p.progressInk(p.accent)) < 3)
      'Insufficient progress contrast',
    for (final v in ButtonVariant.values)
      if (contrastRatio(p.fill(v), p.foreground(v)) < 4.5) 'Low contrast on $v',
    for (final w in viewportWidths)
      if (!t.inset.at(w.toDouble()).isFinite ||
          t.inset.at(w.toDouble()) < 0 ||
          t.columns.at(w.toDouble()) < 1 ||
          w - 2 * t.inset.at(w.toDouble()) <
              t.columns.at(w.toDouble()) * t.targetSize +
                  (t.columns.at(w.toDouble()) - 1) * t.gap)
        'Invalid layout at $w',
  ];
}
