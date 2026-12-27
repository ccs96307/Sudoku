import 'dart:convert';
import 'dart:io';

import 'package:still_sudoku/generator/rating.dart';
import 'package:still_sudoku/sudoku_engine.dart';

/// Writes one verified result per line for the independent Node comparison.
void main(List<String> args) {
  final days = args.isEmpty ? 32 : int.parse(args.single);
  final ids = <String>{}, boards = <String>{};
  final fallback = {for (final level in levels) level: 0};
  final start = DateTime.utc(2024, 1, 1);
  for (var i = 0; i < days; i++) {
    final day = civilDate(start.add(Duration(days: i)));
    for (final level in levels) {
      final game = dailyPuzzle(day, level);
      final cells = game.puzzle.expand((row) => row).toList();
      final answer = solveSudoku(game.puzzle);
      if (!ids.add(game.id) ||
          !boards.add(cells.join()) ||
          countSolutions(game.puzzle) != 1 ||
          rateUnique(cells).level != level ||
          jsonEncode(answer) != jsonEncode(game.solution) ||
          jsonEncode(game.toJson()) !=
              jsonEncode(dailyPuzzle(day, level).toJson())) {
        throw StateError('Invalid, duplicate or unstable: ${game.id}');
      }
      if (game.fallback) fallback[level] = fallback[level]! + 1;
      stdout.writeln(jsonEncode(game.toJson()));
    }
  }
  stderr.writeln(
    '${ids.length} unique puzzles validated, fallbacks: $fallback',
  );
}
