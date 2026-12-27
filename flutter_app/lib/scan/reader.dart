import 'classifier.dart';
import 'features.dart';
import 'geometry.dart';

class Reading {
  const Reading(
    this.digits,
    this.uncertain,
    this.board,
    this.score,
    this.turns,
  );
  final List<int> digits;
  final Set<int> uncertain;
  final Luma board;
  final double score;
  final int turns;

  /// A clipped grid often has strong outer edges but no coherent digit layout.
  bool get plausible => score >= .60 && digits.where((n) => n > 0).length >= 12;
}

Set<int> conflicts(List<int> digits) {
  final seen = <int, int>{};
  final result = <int>{};
  for (var i = 0; i < 81; i++) {
    final d = digits[i];
    if (d == 0) continue;
    for (final unit in [i ~/ 9, 9 + i % 9, 18 + i ~/ 27 * 3 + i % 9 ~/ 3]) {
      final key = unit * 10 + d;
      final previous = seen[key];
      if (previous != null) {
        result
          ..add(previous)
          ..add(i);
      }
      seen[key] = i;
    }
  }
  return result;
}

/// Scores rotations on the observed print, never substitutes a guessed
/// solution for a clue. Corrections always remain under player control.
Reading readBoard(
  Luma source,
  List<Corner> corners,
  DigitModel model, {
  int? orientation,
}) {
  if (!validCorners(corners)) throw const FormatException('Invalid outline.');
  Reading? best;
  for (final turn in orientation == null ? [0, 1, 2, 3] : [orientation]) {
    final points = [for (var i = 0; i < 4; i++) corners[(i + turn) % 4]];
    final board = Projection(points).warp(source, boardSize);
    final cells = extractCells(board);
    final digits = List.filled(81, 0);
    final uncertain = <int>{};
    var sum = 0.0, count = 0;
    for (var i = 0; i < 81; i++) {
      final cell = cells[i];
      if (cell == null) continue;
      final result = model.classify(cell);
      final confidence = result.confidence;
      if (confidence < .87 || result.digit == 0) uncertain.add(i);
      digits[i] = result.digit;
      if (result.digit > 0) {
        sum += confidence;
        count++;
      }
    }
    final duplicates = conflicts(digits);
    final score = count == 0
        ? 0.0
        : (sum - .6 * duplicates.length) / (count < 17 ? 17 : count);
    if (best == null || score > best.score) {
      best = Reading(digits, uncertain, board, score, turn);
    }
    if (score > .965 && count >= 17) break;
  }
  return best!;
}
