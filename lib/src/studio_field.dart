part of '../arcane_ui_theme.dart';

/// Fields of the Studio family. They sit on the page color inside one edge,
/// in the measures of the theme.
extension _StudioFields on FieldFace {
  double get _studioText => _theme.controls.fontSize;
  double get _studioLine =>
      (_studioText * (multiline ? 1.5 : 1.4)).roundToDouble();

  /// Text in a field starts 2 px further out than the label of a button.
  double get _studioInset => math.max(2, _theme.controls.paddingX - 2);

  double get _studioPadding =>
      multiline ? 5 : math.max(0, (height - lineHeight) / 2 - borderWidth);
}
