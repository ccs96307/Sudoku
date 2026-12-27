import 'random.dart';
import 'rating.dart';

final _sizes = List.generate(1024, (n) {
  var count = 0;
  for (; n > 0; n &= n - 1) {
    count++;
  }
  return count;
});

/// Bit-mask MRV version of the existing backtracker for repeated clue removal.
/// The search unwinds every placement even when it reaches its solution limit.
class GridSearch {
  GridSearch(this.cells) {
    for (var i = 0; i < cells.length; i++) {
      if (cells[i] == 0) {
        _empty.add(i);
      } else {
        _toggle(i, 1 << cells[i]);
      }
    }
  }

  final List<int> cells;
  final _empty = <int>[];
  final _used = List.filled(27, 0);
  List<int>? first;

  void _toggle(int i, int bit) {
    _used[i ~/ 9] ^= bit;
    _used[9 + i % 9] ^= bit;
    _used[18 + boxOf(i)] ^= bit;
  }

  int search({int depth = 0, int limit = 2, PuzzleRandom? random}) {
    if (depth == _empty.length) {
      first ??= List.of(cells);
      return 1;
    }
    var smallest = 10, best = depth, mask = 0;
    for (var j = depth; j < _empty.length; j++) {
      final i = _empty[j];
      final bits =
          allDigits &
          ~(_used[i ~/ 9] | _used[9 + i % 9] | _used[18 + boxOf(i)]);
      final size = _sizes[bits];
      if (size == 0) return 0;
      if (size >= smallest) continue;
      smallest = size;
      best = j;
      mask = bits;
      if (size == 1) break;
    }
    final cell = _empty[best];
    _empty[best] = _empty[depth];
    _empty[depth] = cell;
    var count = 0;
    while (mask != 0 && count < limit) {
      var remaining = mask;
      if (random != null && smallest > 1) {
        final skip = random.next() % _sizes[mask];
        for (var j = 0; j < skip; j++) {
          remaining &= remaining - 1;
        }
      }
      final bit = remaining & -remaining;
      mask ^= bit;
      cells[cell] = bit.bitLength - 1;
      _toggle(cell, bit);
      count += search(depth: depth + 1, limit: limit - count, random: random);
      _toggle(cell, bit);
      cells[cell] = 0;
    }
    _empty[depth] = _empty[best];
    _empty[best] = cell;
    return count;
  }
}
