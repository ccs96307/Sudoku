import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:still_sudoku/sudoku_engine.dart';

/// A printed-style puzzle drawn only by the test, never a player's photo.
Uint8List printedGrid(SudokuGrid grid) {
  final photo = img.Image(width: 840, height: 940);
  final ink = img.ColorRgb8(20, 20, 20);
  img.fill(photo, color: img.ColorRgb8(248, 246, 239));
  for (var i = 0; i <= 9; i++) {
    final line = i % 3 == 0 ? 6 : 2;
    final x = 60 + i * 80;
    final y = 110 + i * 80;
    img.drawLine(
      photo,
      x1: x,
      y1: 110,
      x2: x,
      y2: 830,
      thickness: line,
      color: ink,
    );
    img.drawLine(
      photo,
      x1: 60,
      y1: y,
      x2: 780,
      y2: y,
      thickness: line,
      color: ink,
    );
  }
  for (var row = 0; row < 9; row++) {
    for (var column = 0; column < 9; column++) {
      final digit = grid[row][column];
      if (digit != 0) {
        img.drawString(
          photo,
          '$digit',
          font: img.arial48,
          x: 86 + column * 80,
          y: 122 + row * 80,
          color: ink,
        );
      }
    }
  }
  return img.encodePng(photo);
}
