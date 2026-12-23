part of '../../arcane_ui_theme.dart';

const FontConfig _neuComicFonts = FontConfig(
  heading: 'Bangers',
  control: 'ArcaneComic',
);

const ArcaneTheme _neuComic = ArcaneTheme(
  'NeuComic',
  galleryCaptionPlacement: ArcaneGalleryCaptionPlacement.belowMedia,
  surfaceStyle: SurfaceStyle.bold,
  icons: ThemeIcons(expand: '＋', collapse: '−', size: 22),
  colors: Palette.fromThemePalette(_neuComicLight),
  darkColors: Palette.fromThemePalette(_neuComicDark),
  fonts: _neuComicFonts,
  radii: RadiusConfig(xs: 2, sm: 2, md: 3),
  controls: ControlConfig(
    buttonStyle: ButtonStyleId.neucomic,
    heightSm: 36,
    heightMd: 42,
    heightLg: 50,
    paddingX: 16,
    labelGap: 10,
  ),
  motion: MotionConfig(),
  columns: ArcaneTheme.grid,
  gap: 16,
  elevation: 3,
  headingSize: 34,
);

const ThemePalette _neuComicLight = ThemePalette(
  isDark: false,
  background: 0xfffaf8f2,
  backgroundSecondary: 0xfff1ede2,
  backgroundTertiary: 0xffe8e2d3,
  foreground: 0xff171717,
  card: 0xffffffff,
  cardForeground: 0xff171717,
  cardHover: 0xfffff6cf,
  popover: 0xffffffff,
  popoverForeground: 0xff171717,
  primary: 0xffff4444,
  primaryForeground: 0xff171717,
  primaryContainer: 0xffffe3df,
  secondary: 0xfff1ede2,
  secondaryForeground: 0xff171717,
  secondaryContainer: 0xfff8f5ec,
  accent: 0xffffe98a,
  accentForeground: 0xff171717,
  accentHover: 0xffffdf5c,
  accentContainer: 0xfffff6cf,
  muted: 0xfff1ede2,
  mutedForeground: 0xff55524b,
  destructive: 0xffa31621,
  destructiveForeground: 0xffffffff,
  destructiveHover: 0xff86111a,
  destructiveContainer: 0xfff6dcdc,
  success: 0xff88d498,
  successForeground: 0xff171717,
  successHover: 0xff74c886,
  successContainer: 0xffe2f5e6,
  warning: 0xffffd23f,
  warningForeground: 0xff171717,
  warningHover: 0xfff5c21d,
  warningContainer: 0xfffff1c2,
  info: 0xff74b9ff,
  infoForeground: 0xff171717,
  infoHover: 0xff5aa9f7,
  infoContainer: 0xffdceeff,
  border: 0xff171717,
  input: 0xffffffff,
  ring: 0xff171717,
  overlay: 0x80000000,
  navbar: 0xccfaf8f2,
  codeBackground: 0xffffffff,
  textInks: {
    0xffff4444: 0xffd80000,
    0xff88d498: 0xff2c7a3c,
    0xffffd23f: 0xff866700,
    0xff74b9ff: 0xff0069d4,
  },
);

const ThemePalette _neuComicDark = ThemePalette(
  isDark: true,
  background: 0xff14161b,
  backgroundSecondary: 0xff20242c,
  backgroundTertiary: 0xff2d323c,
  foreground: 0xfff3ecdc,
  card: 0xff20242c,
  cardForeground: 0xfff3ecdc,
  cardHover: 0xff2d323c,
  popover: 0xff20242c,
  popoverForeground: 0xfff3ecdc,
  primary: 0xffff5147,
  primaryForeground: 0xff171717,
  primaryContainer: 0xff432428,
  secondary: 0xff2d323c,
  secondaryForeground: 0xfff3ecdc,
  secondaryContainer: 0xff1a1d24,
  accent: 0xffffd84d,
  accentForeground: 0xff171717,
  accentHover: 0xffffe27a,
  accentContainer: 0xff3c3723,
  muted: 0xff2d323c,
  mutedForeground: 0xffb9b2a3,
  destructive: 0xffc4232f,
  destructiveForeground: 0xffffffff,
  destructiveHover: 0xffa91c27,
  destructiveContainer: 0xff3f1f26,
  success: 0xff88d498,
  successForeground: 0xff171717,
  successHover: 0xff9ee0ac,
  successContainer: 0xff24362f,
  warning: 0xffffd23f,
  warningForeground: 0xff171717,
  warningHover: 0xffffdf73,
  warningContainer: 0xff3c3723,
  info: 0xff74b9ff,
  infoForeground: 0xff171717,
  infoHover: 0xff94c9ff,
  infoContainer: 0xff22334a,
  border: 0xffece2cd,
  input: 0xff15181e,
  ring: 0xfff3ecdc,
  overlay: 0x80000000,
  navbar: 0xcc14161b,
  codeBackground: 0xff15181e,
  textInks: {0xffc4232f: 0xffe77880},
);

/// The inks and drawn shapes of the printed page. Both hosts read them, so a
/// panel, a burst or a balloon has the same outline everywhere.
class ComicPrint {
  final ThemePalette palette;
  const ComicPrint(this.palette);

  /// The inks of [theme], or null for other themes and in high contrast.
  static ComicPrint? of(ArcaneTheme theme) => switch (theme.colors.roles) {
    final ThemePalette roles
        when theme.controls.buttonStyle == ButtonStyleId.neucomic =>
      ComicPrint(roles),
    _ => null,
  };

  /// Key line of panels and controls.
  int get line => palette.border;

  /// Thin rules between the rows of a panel. Full cream lines would crowd the
  /// dark page.
  int get rule => palette.isDark
      ? PaletteGenerator.blendColors(palette.border, palette.card, .55)
      : palette.border;

  /// Narration boxes, and whatever the pointer is over.
  int get caption => palette.accent;
  int get captionInk => palette.accentForeground;

  /// Paper under the pointer where the label keeps its own ink.
  int get hover => palette.accentContainer;

  /// Error text and the frame of an invalid field. The red of a destructive
  /// button is too dark for the night page.
  int get alarm =>
      Palette.fromThemePalette(palette).textInk(palette.destructive);

  /// Paper of a chosen item and the dots printed on it.
  int get tone => PaletteGenerator.blendColors(
    palette.primary,
    palette.card,
    palette.isDark ? .12 : .08,
  );
  int get dot => PaletteGenerator.blendColors(
    palette.primary,
    palette.card,
    palette.isDark ? .42 : .4,
  );

  /// Dots on the empty part of a meter or a scrollbar.
  int get grain => PaletteGenerator.blendColors(line, palette.card, .3);

  /// Black dots over a solid color.
  static const int overprint = 0x33000000;

  /// The pen leans on the right and bottom edge of a control.
  static const double lean = 1;

  /// Rows of dots are staggered by half of this distance.
  static const double pitch = 6;
  static const double dotRadius = 1.25;

  /// Dots of a chosen item grow towards its lower edge over this height.
  static const double rampHeight = 26;
  static double rampRadius(double fromBottom) =>
      2.5 - 2 * (fromBottom / rampHeight).clamp(0.0, 1.0);

  /// Outer corners of a hand-ruled frame, clockwise from the top left. The
  /// inside is straight, [weight] from the edges of the box, and no side keeps
  /// one width from end to end. The heavy corner reaches past the box by up to
  /// [frameReach] times the weight.
  static List<(double, double)> frame(
    double width,
    double height,
    double weight,
  ) => [
    (weight * .45, weight * .5),
    (width, weight * .05),
    (width + weight * frameReach, height + weight * frameReach),
    (weight * .2, height - weight * .15),
  ];
  static const double frameReach = .3;

  /// Outline and inside of the chosen tab of a strip, from its foot at the
  /// left to the one at the right. The upper edge climbs within [tabHead], and
  /// the feet stand open on the line of the strip.
  static ({List<(double, double)> outside, List<(double, double)> inside}) tab(
    double width,
    double height,
  ) => (
    outside: [(0, height), (.4, 5.4), (width, .4), (width, height)],
    inside: [(2, height), (2.2, 7.6), (width - 3, 3.4), (width - 3, height)],
  );
  static const double tabHead = 8;

  static const List<double> _spikes = [
    1,
    .86,
    .97,
    .9,
    1,
    .84,
    .95,
    .92,
    .99,
    .87,
    .96,
    .9,
  ];

  /// A burst around the origin with a radius of one. The spikes are uneven.
  static List<(double, double)> burst({int points = 12, double inner = .68}) =>
      [
        for (int i = 0; i < 2 * points; i++)
          if (i.isEven ? _spikes[(i ~/ 2) % _spikes.length] : inner
              case final double reach)
            (
              reach * math.sin(math.pi * i / points),
              -reach * math.cos(math.pi * i / points),
            ),
      ];

  /// Shock lines around the origin, from the boldest to the thinnest. They
  /// trail it when the drawing turns clockwise. Each is a wedge with its tip
  /// towards the middle.
  static List<List<(double, double)>> rays({int count = 10}) => [
    for (int i = 0; i < count; i++)
      if (-2 * math.pi * i / count case final double turn)
        if (.17 * (1 - .8 * i / count) case final double half)
          [
            (.34 * math.sin(turn), -.34 * math.cos(turn)),
            (math.sin(turn + half), -math.cos(turn + half)),
            (math.sin(turn - half), -math.cos(turn - half)),
          ],
  ];

  /// Width and depth of one tooth in a [stamp].
  static const double tooth = 8, bite = 4;

  /// The cut edge of a paper stamp, clockwise from the top left. [inset] keeps
  /// half of the outline inside the box.
  static List<(double, double)> stamp(
    double width,
    double height, {
    double inset = 1,
  }) {
    final double low = inset + bite;
    List<(double, double)> side(double length) {
      final int teeth = math.max(1, (length / tooth).round());
      final double step = length / teeth;
      return [
        (low, low),
        for (int i = 0; i < teeth; i++) ...[
          (step * (i + .5), inset),
          if (i < teeth - 1) (step * (i + 1), low),
        ],
      ];
    }

    final List<(double, double)> across = side(width), down = side(height);
    return [
      ...across,
      for (final (double along, double depth) in down) (width - depth, along),
      for (final (double along, double depth) in across)
        (width - along, height - depth),
      for (final (double along, double depth) in down) (depth, height - along),
    ];
  }

  /// Tail of a balloon that hangs below its speaker: the foot at the left, two
  /// curves that meet in the tip, and the foot at the right. The feet lie on
  /// the lower edge of a [tailWidth] by [tailHeight] box.
  static const double tailWidth = 22, tailHeight = 16;
  static const List<(double, double)> tail = [
    (4, 16),
    (8, 8),
    (2, 1),
    (15, 5),
    (18, 16),
  ];

  /// Corners of a quote balloon, clockwise from the top left, and how much
  /// larger its [tail] is.
  static const List<double> balloon = [30, 36, 28, 34];
  static const double quoteTail = 1.5;

  /// A brushed tick on a 32 unit grid that breaks out of its box.
  static const List<(double, double)> tick = [
    (4.5, 17.5),
    (9, 14.2),
    (13.6, 20.2),
    (17.4, 14.2),
    (22.4, 8),
    (29.5, 2.6),
    (24, 9.6),
    (19.4, 17.4),
    (15.4, 27.4),
    (12.4, 27.6),
    (9, 22.2),
  ];
}
