import 'dart:math' as math;
import 'dart:typed_data';

import 'features.dart';

/// An offline 320 → 64 ReLU → 10 softmax classifier. Index 0 is an artifact.
/// See docs/SCANNING.md for model format, provenance and limitations.
class DigitModel {
  DigitModel(Uint8List data) {
    if (data.length != _weightsCount * 4 + 4 ||
        String.fromCharCodes(data.take(4)) != 'SSD1') {
      throw const FormatException('Unsupported digit model.');
    }
    final bytes = ByteData.sublistView(data);
    for (var i = 0; i < _weightsCount; i++) {
      _weights[i] = bytes.getFloat32(4 + i * 4, Endian.little);
    }
  }

  static const _hidden = 64;
  static const _hiddenBias = featureSize * _hidden;
  static const _output = _hiddenBias + _hidden;
  static const _outputBias = _output + 10 * _hidden;
  static const _weightsCount = _outputBias + 10;
  final _weights = Float32List(_weightsCount);

  ({int digit, double confidence}) classify(Uint8List pixels) {
    final hidden = Float64List(_hidden);
    for (var i = 0; i < _hidden; i++) {
      var sum = 0.0;
      for (var j = 0; j < featureSize; j++) {
        sum += pixels[j] * _weights[i * featureSize + j];
      }
      hidden[i] = math.max(0, sum / 255.0 + _weights[_hiddenBias + i]);
    }
    final scores = Float64List(10);
    var best = 0;
    for (var i = 0; i < 10; i++) {
      var sum = _weights[_outputBias + i];
      for (var j = 0; j < _hidden; j++) {
        sum += hidden[j] * _weights[_output + i * _hidden + j];
      }
      scores[i] = sum;
      if (sum > scores[best]) best = i;
    }
    var total = 0.0;
    for (final value in scores) {
      total += math.exp((value - scores[best]) / 1.65);
    }
    return (digit: best, confidence: 1 / total);
  }
}
