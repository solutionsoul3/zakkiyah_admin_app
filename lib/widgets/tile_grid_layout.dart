import 'package:flutter/material.dart';

/// Two-column tile grid with medium-sized cells on every device and orientation.
class TileGridLayout {
  TileGridLayout._();

  static const int crossAxisCount = 2;

  /// Tile height as a fraction of cell width (medium proportions).
  static const double _heightToWidthRatio = 0.78;

  static const double _minTileHeight = 140;
  static const double _maxTileHeight = 320;

  static double cellWidth(
    double gridWidth, {
    double crossAxisSpacing = 0,
  }) {
    if (gridWidth <= 0) return 0;
    return (gridWidth - crossAxisSpacing * (crossAxisCount - 1)) / crossAxisCount;
  }

  /// Width / height for [SliverGridDelegateWithFixedCrossAxisCount.childAspectRatio].
  static double childAspectRatio(
    double gridWidth, {
    double crossAxisSpacing = 0,
  }) {
    final double width = cellWidth(
      gridWidth,
      crossAxisSpacing: crossAxisSpacing,
    );
    if (width <= 0) return 0.88;
    final double targetHeight = (width * _heightToWidthRatio)
        .clamp(_minTileHeight, _maxTileHeight);
    return width / targetHeight;
  }

  static double labelMinHeight(double cellWidth) {
    return (cellWidth * 0.14).clamp(32, 50);
  }

  static double imageSize(double cellWidth, double cellHeight, {double labelMinHeight = 36}) {
    final double maxFromHeight = cellHeight - labelMinHeight - 12;
    final double maxFromWidth = cellWidth * 0.68;
    final double size = maxFromHeight < maxFromWidth ? maxFromHeight : maxFromWidth;
    return size.clamp(44, 200);
  }

  static double labelFontSize(double cellWidth) {
    return (cellWidth * 0.09).clamp(12, 17);
  }

  static int labelMaxLines(double cellWidth) {
    return cellWidth >= 140 ? 2 : 1;
  }
}
