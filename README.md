# arcane_ui_theme

Adaptive design tokens, color contrast checks and viewport policies for Arcane UI themes on web and Flutter.

[Guide](https://timezone-llc.github.io/arcane_ui_theme/) · [API reference](https://pub.dev/documentation/arcane_ui_theme/latest/) · [pub.dev](https://pub.dev/packages/arcane_ui_theme)

Choose a preset such as `ArcaneTheme.arcane` or the denser `ArcaneTheme.studio`, or supply an `ArcaneTheme` with an explicit compact column count. Set `darkColors` to retain your palette in dark mode. `highContrastColors` takes priority when both preferences are active. Run `validateThemes([theme])` to check every preference combination, including reduced motion. Check target sizes and overflow on real hosts before distributing a theme.

## Custom themes

```dart
const seed = ThemeSeed(primary: 0xff2563eb);
final ocean = ArcaneTheme(
  'Ocean',
  columns: const Adaptive(compact: 1, medium: 2),
  colors: Palette.fromSeed(seed),
  darkColors: Palette.fromSeed(seed.toDark()),
  controls: const ControlConfig(heightMd: 52, heightLg: 60, fontSize: 16),
  motion: const MotionConfig(
    fast: MotionTiming(Duration(milliseconds: 90), Easing.easeIn),
  ),
);
```

Run `validateThemes([ocean])` and review any reported contrast, dimension or timing errors. Pass opaque ARGB colors. Supply a full `ThemePalette` through `Palette.fromThemePalette` when your application already has the generated roles.

`ControlConfig` sets minimum heights, horizontal padding, type size and label spacing. Body and control text can go down to 13 px. The theme's target height takes priority over smaller heights. Set `buttonStyle` to draw the components in one of the preset families. A theme without it takes the `arcane` family in its own colors, corners and sizes, and `studio` reads them too. `MotionConfig` sets separate press, release, dialog and sheet timings. Use `theme.preferences(reduceMotion: true).transitions` to resolve all four to zero duration.

Version 0.6.0 targets Dart 3.13. Use the same version of every Arcane UI package across the shared app and hosts. The 0.1.0 preview ran under Wine as a cross-compiled Windows x64 build. Version 0.6.0 has not been tested on Windows or on a physical phone.

## Development

Run the package checks from this directory.

```sh
dart pub get
dart analyze
dart test
dart run tool/matrix.dart --check
```

[Arcane UI repositories](https://github.com/TimeZone-LLC/arcane_ui#development)
