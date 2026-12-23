part of '../arcane_ui_theme.dart';

/// Minimum row heights and horizontal insets for the documentation styles.
/// Both hosts allow the rows to grow when content wraps or text is scaled.
class TableFace {
  final double columnWidth, headerHeight, rowHeight, inset;
  final int headerWeight;
  final double headerSize;
  const TableFace(
    this.columnWidth,
    this.headerHeight,
    this.rowHeight,
    this.inset,
    this.headerSize,
    this.headerWeight,
  );

  static TableFace? resolve(ArcaneTheme theme, {bool data = false}) =>
      switch (theme.controls.buttonStyle) {
        ButtonStyleId.ascii => TableFace(96, 55, data ? 54 : 58, 12, 16, 700),
        ButtonStyleId.neon => const TableFace(96, 36, 43, 12, 11, 700),
        ButtonStyleId.win95 => const TableFace(72, 24, 24, 6, 14, 400),
        ButtonStyleId.minimalism => const TableFace(128, 40, 39, 8, 11, 500),
        ButtonStyleId.shadcn => const TableFace(128, 40, 40, 12, 14, 500),
        ButtonStyleId.neucomic => const TableFace(70, 44, 49, 12, 14, 700),
        ButtonStyleId.neubrutalism => TableFace(
          92,
          data ? 52 : 56,
          data ? 54 : 58,
          12,
          14,
          700,
        ),
        ButtonStyleId.knowledgeBase => const TableFace(
          110,
          38,
          42,
          10,
          14,
          600,
        ),
        ButtonStyleId.arcane => TableFace(
          116,
          theme.controls.heightMd,
          theme.controls.heightMd + 6,
          theme.controls.paddingX,
          theme.controls.fontSize - 1,
          650,
        ),
        ButtonStyleId.studio => TableFace(
          96,
          theme.controls.heightMd,
          theme.controls.heightMd,
          theme.controls.paddingX,
          theme.controls.fontSize - 1,
          600,
        ),
      };
}
