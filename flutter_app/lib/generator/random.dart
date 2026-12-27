/// V1 uses ASCII keys and explicit 32-bit arithmetic on VM, JS and Android.
int seedFor(String key) {
  var value = 0x811c9dc5;
  for (final byte in key.codeUnits) {
    if (byte > 127) throw ArgumentError('Seed keys must be ASCII.');
    value ^= byte;
    // FNV-1a, split so no intermediate exceeds JS integer precision.
    value = (value * 403 + (value << 24)) & 0xffffffff;
  }
  return value;
}

class PuzzleRandom {
  PuzzleRandom(int seed) : _state = seed == 0 ? 0x6d2b79f5 : seed;
  int _state;

  int next() {
    var x = _state;
    x = (x ^ (x << 13)) & 0xffffffff;
    x ^= x >>> 17;
    _state = (x ^ (x << 5)) & 0xffffffff;
    return _state;
  }

  void shuffle(List<int> values) {
    for (var i = values.length - 1; i > 0; i--) {
      final j = next() % (i + 1);
      final other = values[j];
      values[j] = values[i];
      values[i] = other;
    }
  }
}
