/// The least powerful set of techniques that completes a *unique* grid.
/// A stalled logical solver needs stronger techniques or a branching search.
enum Technique {
  single('easy'),
  hiddenSingle('medium'),
  elimination('hard'),
  search('expert');

  const Technique(this.level);
  final String level;
}

const allDigits = 0x3fe;
final units = <List<int>>[
  for (var r = 0; r < 9; r++) [for (var c = 0; c < 9; c++) r * 9 + c],
  for (var c = 0; c < 9; c++) [for (var r = 0; r < 9; r++) r * 9 + c],
  for (var b = 0; b < 9; b++)
    [for (var i = 0; i < 9; i++) b ~/ 3 * 27 + b % 3 * 3 + i ~/ 3 * 9 + i % 3],
];
final peers = [
  for (var i = 0; i < 81; i++)
    ({
      ...units[i ~/ 9],
      ...units[9 + i % 9],
      ...units[18 + boxOf(i)],
    }..remove(i)).toList(),
];

int boxOf(int i) => i ~/ 27 * 3 + i % 9 ~/ 3;
bool _single(int bits) => bits != 0 && (bits & (bits - 1)) == 0;

Technique rateUnique(List<int> board) {
  final options = List.filled(81, allDigits);
  var left = 81;
  void place(int i, int bit) {
    left--;
    options[i] = 0;
    for (final j in peers[i]) {
      options[j] &= ~bit;
    }
  }

  for (var i = 0; i < 81; i++) {
    if (board[i] != 0) place(i, 1 << board[i]);
  }
  var level = Technique.single;
  while (left > 0) {
    final before = left;
    for (var i = 0; i < 81; i++) {
      if (_single(options[i])) place(i, options[i]);
    }
    if (left != before) continue;
    if (level == Technique.single) level = Technique.hiddenSingle;
    for (final unit in units) {
      var seen = 0;
      var repeated = 0;
      for (final i in unit) {
        repeated |= seen & options[i];
        seen |= options[i];
      }
      final once = seen & ~repeated;
      if (once == 0) continue;
      for (final i in unit) {
        final bit = once & options[i];
        if (bit != 0) place(i, bit);
      }
    }
    if (left != before) continue;
    level = Technique.elimination;
    if (!_eliminate(options)) return Technique.search;
  }
  return level;
}

/// Both pointing and claiming, plus naked pairs. No guessing in this tier.
bool _eliminate(List<int> options) {
  var changed = false;
  void remove(int i, int bits) {
    if (options[i] & bits != 0) {
      options[i] &= ~bits;
      changed = true;
    }
  }

  for (var u = 0; u < 27; u++) {
    final unit = units[u];
    for (final i in unit) {
      final pair = options[i];
      if (pair == 0 || !_single(pair & (pair - 1))) continue;
      if (unit.where((j) => options[j] == pair).length != 2) continue;
      for (final j in unit) {
        if (options[j] != pair) remove(j, pair);
      }
    }
    for (var bit = 2; bit <= 512; bit <<= 1) {
      var row = -1, col = -1, box = -1;
      for (final i in unit) {
        if (options[i] & bit == 0) continue;
        if (row == -1) {
          row = i ~/ 9;
          col = i % 9;
          box = boxOf(i);
        } else {
          if (row != i ~/ 9) row = -2;
          if (col != i % 9) col = -2;
          if (box != boxOf(i)) box = -2;
        }
      }
      if (u < 18 && box >= 0) {
        for (final i in units[18 + box]) {
          if ((u < 9 ? i ~/ 9 : 9 + i % 9) != u) remove(i, bit);
        }
      } else if (u >= 18) {
        if (row >= 0) {
          for (final i in units[row]) {
            if (boxOf(i) != u - 18) remove(i, bit);
          }
        }
        if (col >= 0) {
          for (final i in units[col + 9]) {
            if (boxOf(i) != u - 18) remove(i, bit);
          }
        }
      }
    }
  }
  return changed;
}
