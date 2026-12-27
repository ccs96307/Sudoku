import 'dart:math' as math;
import 'dart:typed_data';

/// Grayscale pixels, row major. No Flutter or platform dependency.
class Luma {
  const Luma(this.width, this.height, this.pixels);
  factory Luma.fromRgba(int width, int height, Uint8List rgba) {
    if (width < 90 ||
        height < 90 ||
        width * height > 2600000 ||
        rgba.length != 4 * width * height) {
      throw const FormatException('Invalid input size.');
    }
    final pixels = Uint8List(width * height);
    for (var i = 0; i < pixels.length; i++) {
      final start = 4 * i;
      pixels[i] =
          ((rgba[start] * 54 + rgba[start + 1] * 183 + rgba[start + 2] * 18) /
                  255)
              .round();
    }
    return Luma(width, height, pixels);
  }

  final int width, height;
  final Uint8List pixels;

  Uint8List threshold(int radius, int bias) {
    final stride = width + 1;
    final sums = Int32List(stride * (height + 1));
    final ink = Uint8List(pixels.length);
    for (var y = 0; y < height; y++) {
      var sum = 0;
      for (var x = 0; x < width; x++) {
        sum += pixels[y * width + x];
        sums[(y + 1) * stride + x + 1] = sums[y * stride + x + 1] + sum;
      }
    }
    for (var y = 0; y < height; y++) {
      final top = math.max(0, y - radius),
          bottom = math.min(height, y + radius + 1);
      for (var x = 0; x < width; x++) {
        final left = math.max(0, x - radius),
            right = math.min(width, x + radius + 1);
        final sum =
            sums[bottom * stride + right] -
            sums[top * stride + right] -
            sums[bottom * stride + left] +
            sums[top * stride + left];
        final i = y * width + x;
        if ((pixels[i] + bias) * (right - left) * (bottom - top) < sum) {
          ink[i] = 1;
        }
      }
    }
    return ink;
  }
}

typedef Corner = math.Point<double>;

/// Inverse homography from a unit square to an ordered quadrilateral.
class Projection {
  Projection(List<Corner> p) {
    final a = p[0], b = p[1], c = p[2], d = p[3];
    final x1 = b.x - c.x, x2 = d.x - c.x, y1 = b.y - c.y, y2 = d.y - c.y;
    final x3 = a.x - b.x + c.x - d.x, y3 = a.y - b.y + c.y - d.y;
    final det = x1 * y2 - x2 * y1;
    if (det.abs() < 1e-6) throw const FormatException('Degenerate corners');
    g = (x3 * y2 - x2 * y3) / det;
    h = (x1 * y3 - x3 * y1) / det;
    x0 = a.x;
    y0 = a.y;
    xu = b.x * (1 + g) - a.x;
    xv = d.x * (1 + h) - a.x;
    yu = b.y * (1 + g) - a.y;
    yv = d.y * (1 + h) - a.y;
  }
  late final double g, h, x0, y0, xu, xv, yu, yv;

  Luma warp(Luma input, int size) {
    final result = Uint8List(size * size);
    for (var y = 0; y < size; y++) {
      final v = y / (size - 1);
      for (var x = 0; x < size; x++) {
        final u = x / (size - 1), scale = 1 / (g * u + h * v + 1);
        final px = ((xu * u + xv * v + x0) * scale).clamp(
          0.0,
          input.width - 1.001,
        );
        final py = ((yu * u + yv * v + y0) * scale).clamp(
          0.0,
          input.height - 1.001,
        );
        final left = px.floor(), top = py.floor();
        final dx = px - left, dy = py - top;
        final i = top * input.width + left;
        final j = i + input.width;
        final data = input.pixels;
        result[y * size + x] =
            ((data[i] * (1 - dx) + data[i + 1] * dx) * (1 - dy) +
                    (data[j] * (1 - dx) + data[j + 1] * dx) * dy)
                .round();
      }
    }
    return Luma(size, size, result);
  }
}

/// Labels 8-connected ink. Consumes the binary mask, not the photo.
void components(
  Uint8List mask,
  int width,
  void Function(Int32List, int) visit,
) {
  final queue = Int32List(mask.length);
  final height = mask.length ~/ width;
  for (var start = 0; start < mask.length; start++) {
    if (mask[start] == 0) continue;
    mask[start] = 0;
    queue[0] = start;
    var n = 1;
    for (var head = 0; head < n; head++) {
      final i = queue[head], x = i % width, y = i ~/ width;
      final x0 = math.max(x - 1, 0), x1 = math.min(x + 1, width - 1);
      for (var r = math.max(y - 1, 0); r <= math.min(y + 1, height - 1); r++) {
        for (var c = x0; c <= x1; c++) {
          final j = r * width + c;
          if (mask[j] != 0) {
            mask[j] = 0;
            queue[n++] = j;
          }
        }
      }
    }
    visit(queue, n);
  }
}

/// Large, connected printed lines propose the board. Score their periodicity
/// after rectification so an outer page frame cannot masquerade as a puzzle.
List<Corner>? locateBoard(Luma source) {
  final w = source.width, h = source.height;
  final shorter = math.min(w, h);
  final radius = (shorter / 35).round().clamp(6, 36);
  List<Corner>? winner;
  var best = 0.0;
  for (final bias in [12, 6, 22]) {
    final mask = source.threshold(radius, bias);
    components(mask, w, (queue, n) {
      if (n < shorter * 2) return;
      var tl = queue[0], tr = tl, bl = tl, br = tl;
      var minSum = w + h, maxSum = 0, minDiff = w + h, maxDiff = -w - h;
      for (var k = 0; k < n; k++) {
        final i = queue[k], x = i % w, y = i ~/ w;
        if (x + y < minSum) {
          tl = i;
          minSum = x + y;
        }
        if (x + y > maxSum) {
          br = i;
          maxSum = x + y;
        }
        if (x - y < minDiff) {
          bl = i;
          minDiff = x - y;
        }
        if (x - y > maxDiff) {
          tr = i;
          maxDiff = x - y;
        }
      }
      final p = [
        for (final i in [tl, tr, br, bl])
          Corner((i % w).toDouble(), (i ~/ w).toDouble()),
      ];
      final sides = [
        for (var i = 0; i < 4; i++) p[i].distanceTo(p[(i + 1) % 4]),
      ];
      final minSide = sides.reduce(math.min), maxSide = sides.reduce(math.max);
      if (minSide < shorter * .25 || minSide < maxSide * .48 || minSide < 90) {
        return;
      }
      if (!validCorners(p)) return;
      final small = Projection(p).warp(source, 270);
      final binary = small.threshold(10, 10);
      var score = 0.0;
      for (final vertical in [false, true]) {
        for (var line = 1; line < 9; line++) {
          var peak = 0;
          for (var j = line * 30 - 7; j <= line * 30 + 7; j++) {
            var count = 0;
            for (var i = 4; i < 266; i++) {
              count += binary[vertical ? i * 270 + j : j * 270 + i];
            }
            peak = math.max(peak, count);
          }
          score += math.pow(peak / 262, 1.5);
        }
      }
      score *= math.sqrt((minSide * maxSide) / (w * h));
      if (score > best && score > 1.65) {
        winner = p;
        best = score;
      }
    });
    if (best > 12.5) break;
  }
  return winner;
}

bool validCorners(List<Corner> corners) {
  if (corners.length != 4) return false;
  for (var i = 0; i < 4; i++) {
    final a = corners[i], b = corners[(i + 1) % 4], c = corners[(i + 2) % 4];
    final ab = b - a, bc = c - b;
    if (ab.x * bc.y - ab.y * bc.x <= 1 || a.distanceTo(b) < 36) return false;
  }
  return true;
}
