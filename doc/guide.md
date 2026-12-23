## Getting started

Use `arcane_ui_theme` when you need to choose colors, size a control or calculate a responsive layout in plain Dart. A project that already imports `package:arcane_ui/arcane_ui.dart` has these types available through the core library.

For a standalone Dart package, add the beta dependency from the directory containing your `pubspec.yaml`.

```sh
dart pub add arcane_ui_theme:0.1.0-beta.1
```

Save this example as `tool/preview.dart` and run `dart run tool/preview.dart`. It shows which layout a reading list would use on a phone, tablet and desktop.

```dart
import 'package:arcane_ui_theme/arcane_ui_theme.dart';

void main() {
  const theme = ArcaneTheme.knowledgeBase;
  for (final width in [375.0, 768.0, 1440.0]) {
    final columns = theme.columns.at(width);
    final inset = theme.inset.at(width);
    print('$width px, $columns columns, $inset px inset');
  }
}
```

The first two widths select a single column. At 1440 logical pixels, Knowledge base uses two. Switch to `ArcaneTheme.shadcn` and run it again to see the same list use one, two and four columns.

## Choose a preset

The ten entries in [ArcaneTheme.presets](https://pub.dev/documentation/arcane_ui_theme/latest/arcane_ui_theme/ArcaneTheme-class.html) are complete themes. Each one sets light and dark color roles, typefaces, corner radii and motion timings, and names the family that draws the built-in components. Use the constants directly in Dart. For a theme picker, show the `name` of each entry and keep the selected theme as the base for user preferences.

| Constant on ArcaneTheme | Surface | Distinguishing behavior |
| --- | --- | --- |
| `arcane` | Paper | Violet on lilac, a thin lip under raised surfaces and pixels at the ends of bars |
| `studio` | Outlined | Flat 1 px rules, 13 px type, 28 px controls and one blue |
| `shadcn` | Outlined | Thin borders, 8 px controls and 10 px cards |
| `ascii` | Terminal | ArcaneMono text and frames drawn from box characters |
| `minimalism` | Plain | Square corners, Hack on the controls and a 20 px gap |
| `neon` | Glow | One electric green, lit controls and Space Grotesk |
| `neubrutalism` | Bold | 3 px outlines, hard shadows and Syne headings |
| `neuComic` | Bold | Bangers headings, capitals on buttons and captions below media |
| `win95` | Classic | Beveled controls, a pixel font and zero transition duration |
| `knowledgeBase` | Paper | Source Serif 4 on paper, navy ink and a two-column maximum |

To use a family with other colors, call `recolor`. It keeps the layout, type and skin of the preset.

```dart
const seed = ThemeSeed(primary: 0xff7a1f2b);
final archive = ArcaneTheme.knowledgeBase.recolor(
  'Archive',
  colors: Palette.fromSeed(seed),
  darkColors: Palette.fromSeed(seed.toDark()),
);
```

Every preset has a light and a dark palette. To check that a brightness toggle works, compare the resolved `colors.background` and `colors.surface` values in both modes.

## Follow system preferences

In a shared Arcane app, put an `ArcaneThemeProvider` above the screen that should change. This example follows the device until the user chooses light or dark mode. It also preserves the device's contrast and motion settings.

```dart
import 'package:arcane_ui/arcane_ui.dart';

Widget themedReader(BuildContext context, Widget reader,
    {ThemeMode mode = ThemeMode.system}) {
  final system = context.systemAppearance;
  return ArcaneThemeProvider(
    theme: ArcaneTheme.knowledgeBase,
    brightness: mode.resolve(system.brightness),
    highContrast: system.highContrast,
    reduceMotion: system.reduceMotion,
    child: reader,
  );
}
```

Call `themedReader(context, reader)` from your widget's `build` method. Descendants read `context.theme` beneath the provider. The context used to construct the provider still belongs to the parent.

Pass brightness explicitly. The provider defaults to `Brightness.dark`. When both dark mode and high contrast are active, `highContrastColors` supplies the palette. The provider still reports the requested brightness through `context.brightness`.

In plain Dart, call `base.preferences(dark: true, reduceMotion: true)` to inspect a resolved theme. Recompute from the original base each time. Reusing an already resolved theme can carry the previous colors or a reduced-motion setting into the next preview.

## Build a custom palette

Start with one opaque ARGB color. The leading `ff` in `0xff2563eb` sets full opacity. [Palette.fromSeed](https://pub.dev/documentation/arcane_ui_theme/latest/arcane_ui_theme/Palette-class.html) derives foregrounds and surfaces. Set `foreground`, `card`, `muted` or `input` on the seed to choose one of those yourself. Supply the dark palette separately so dark mode keeps your primary color.

```dart
import 'package:arcane_ui_theme/arcane_ui_theme.dart';

const seed = ThemeSeed(primary: 0xff2563eb);

final ocean = ArcaneTheme(
  'Ocean',
  columns: const Adaptive(compact: 1, medium: 2, wide: 3),
  colors: Palette.fromSeed(seed),
  darkColors: Palette.fromSeed(seed.toDark()),
  highContrastColors: Palette.contrast,
  fonts: const FontConfig.system(),
  radii: const RadiusConfig.compact(),
  controls: const ControlConfig(
    heightSm: 44,
    heightMd: 48,
    heightLg: 56,
    fontSize: 16,
  ),
  motion: const MotionConfig(
    fast: MotionTiming(Duration(milliseconds: 90), Easing.easeOut),
  ),
);

void main() {
  final issues = validateThemes([ocean]);
  if (issues.isNotEmpty) throw StateError(issues.join('\n'));
  print(ocean.preferences(dark: true).columns.at(1100));
}
```

This example prints `2`. Pass `ocean` to the provider in place of the preset. If you already maintain a complete set of generated color roles, pass a `ThemePalette` to `Palette.fromThemePalette`.

Pair `ink` or `muted` with `background` and `surface`. For a primary action, use `onAccent` over `accent`. The `focusRing` getter falls back to `ink` when the generated ring lacks sufficient contrast on either background.

## Adapt to available width

Use the logical width available to the widget. In a split view, the content pane can be compact even on a large monitor. Read the pane's `maxWidth` in a `LayoutBuilder` and pass it to both `columns.at` and `inset.at`.

| Width class | Logical pixels | Default grid | Default side inset |
| --- | --- | --- | --- |
| Compact | Below 600 | 1 | 16 |
| Medium | 600 to under 1024 | 2 | 28 |
| Expanded | 1024 to under 1440 | 3 | 40 |
| Wide | 1440 and above | 4 | 40 |

`Adaptive<T>` requires a compact value. A missing class inherits the closest smaller value. Ocean leaves out `expanded`, so a pane at 1100 px keeps the two-column medium layout.

After accounting for padding and gaps, calculate the space each item can occupy.

```dart
double itemWidth(ArcaneTheme theme, double width) {
  final count = theme.columns.at(width);
  final inner = width - 2 * theme.inset.at(width);
  return (inner - (count - 1) * theme.gap) / count;
}
```

If your parent already applied the inset, use its inner width directly. Subtracting the inset twice causes excess whitespace around narrow lists.

## Size controls and tune motion

`ControlConfig.buttonStyle` names the family that draws the components. A theme without it takes the `arcane` family, which reads the corner radius, control heights, padding, type sizes, fonts and elevation of your theme. The `studio` family reads the same measures and stays flat at any elevation. A palette of six colors is enough: the other color roles are derived from it. High contrast mode turns the skins off.

`controlHeight(ButtonSize.sm)` respects the theme's minimum target. For example, a requested 32 px small height resolves to 44 px with the default target. Keep small, medium and large heights in ascending order. Leave room for a second line of text when the user increases their text size.

`FontConfig.system()` uses generic families. When supplying custom families, set one name per role and register those fonts in each host. The `heading` and `control` roles follow `sans` when you leave them out. Buttons, tabs, menus and field labels use `control`. A missing font can change line breaks even when all the spacing values match.

With an explicit `MotionConfig`, choose among `fast`, `base`, `slow` and `slower` through `theme.transitions`. Without that configuration, the four timings inherit the theme's duration and easing. Read the resolved transitions for custom animations so reduced motion can set every duration to zero.

## Check a theme before release

Run [validateThemes](https://pub.dev/documentation/arcane_ui_theme/latest/arcane_ui_theme/validateThemes.html) on the complete list offered by your picker. It catches duplicate names as well as errors across all eight combinations of brightness, contrast and motion preferences. Use `validateTheme` for a single resolved state. `validatePreset` lists the color roles, typefaces, corner radii and motion timings a theme has not set for itself.

| Report | What to inspect |
| --- | --- |
| Insufficient text contrast | Check both ink colors on the page and card surfaces. Text needs at least 4.5 to 1. |
| Low contrast on a button | Compare the reported variant's foreground and fill. |
| Invalid layout at a width | Check the space left for each target after the side insets and gaps. |
| Insufficient progress contrast | Compare the progress indicator with its track. The minimum is 3 to 1. |

The [preset matrix](https://github.com/TimeZone-LLC/arcane_ui_theme/blob/main/doc/themes.csv) records colors, contrast, dimensions and durations. From a checkout of the theme repository, run `dart run tool/matrix.dart --check` to compare it with the current presets. Finally, inspect a real screen at 320 px and just above and below each breakpoint. Tab through the controls and try long labels at increased text size on both hosts.
