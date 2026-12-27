import 'dart:math' as math;
import 'dart:typed_data';

import 'geometry.dart';

const cellSize = 64;
const boardSize = cellSize * 9;
const featureWidth = 16;
const featureHeight = 20;
const featureSize = featureWidth * featureHeight;

/// Normalized ink density in 16 × 20 bins, independent of the print size.
/// Ignore borders, then select a plausible central component, not grid lines.
List<Uint8List?> extractCells(Luma board) {
  if (board.width != boardSize || board.height != boardSize) {
    throw ArgumentError('Rectify the board before segmentation.');
  }
  final mask = board.threshold(11, 7);
  return [
    for (var i = 0; i < 81; i++)
      _cell(board, mask, (i % 9) * cellSize, (i ~/ 9) * cellSize),
  ];
}

Uint8List? _cell(Luma board, Uint8List mask, int left, int top) {
  const margin = 8;
  const size = cellSize - 2 * margin;
  final local = Uint8List(size * size);
  for (var y = 0; y < size; y++) {
    final i = (top + y + margin) * boardSize + left + margin;
    local.setRange(y * size, (y + 1) * size, mask, i);
  }
  var best = 0.0;
  Uint8List? feature;
  components(local, size, (positions, n) {
    if (n < 32) return;
    var x0 = size, y0 = size, x1 = 0, y1 = 0;
    var centerCount = 0;
    for (var i = 0; i < n; i++) {
      final x = positions[i] % size, y = positions[i] ~/ size;
      x0 = math.min(x0, x);
      x1 = math.max(x1, x);
      y0 = math.min(y0, y);
      y1 = math.max(y1, y);
      if (x >= 9 && x < size - 9 && y >= 9 && y < size - 9) centerCount++;
    }
    final w = x1 - x0 + 1, h = y1 - y0 + 1;
    if (centerCount < 20 ||
        h < 12 ||
        w < 3 ||
        w > h * 1.66 ||
        w > 44 ||
        (h == size && w < 9)) {
      return;
    }
    final score = n + centerCount * 1.2;
    if (score <= best) return;
    var darkest = 255, lightest = 0;
    for (var y = y0; y <= y1; y++) {
      final start = (top + y + margin) * boardSize + left + margin;
      for (var x = x0; x <= x1; x++) {
        final v = board.pixels[start + x];
        darkest = math.min(darkest, v);
        lightest = math.max(lightest, v);
      }
    }
    if (lightest - darkest < math.max(14, lightest * .105)) return;
    best = score;
    // Project the area of each ink pixel into every overlapping bin.
    final sums = Float32List(featureSize);
    final scale = math.min(featureWidth / w, featureHeight / h);
    final dx = (featureWidth - scale * w) * .5;
    final dy = (featureHeight - scale * h) * .5;
    for (var i = 0; i < n; i++) {
      final l = (positions[i] % size - x0) * scale + dx;
      final t = (positions[i] ~/ size - y0) * scale + dy;
      final r = l + scale, b = t + scale;
      for (var y = t.floor(); y < b && y < featureHeight; y++) {
        if (y < 0) continue;
        final vertical = math.min(b, y + 1.0) - math.max(t, y.toDouble());
        for (var x = l.floor(); x < r && x < featureWidth; x++) {
          if (x < 0) continue;
          final horizontal = math.min(r, x + 1.0) - math.max(l, x.toDouble());
          sums[y * featureWidth + x] += vertical * horizontal;
        }
      }
    }
    feature = Uint8List.fromList([
      for (final f in sums) (f * 255).round().clamp(0, 255),
    ]);
  });
  return feature;
}
