import 'dart:async';
import 'dart:math';

import 'generator/generator.dart';
export 'generator/generator.dart';

SudokuGrid copyGrid(SudokuGrid grid) =>
    grid.map((row) => List<int>.of(row)).toList();

bool isValidGrid(SudokuGrid grid) {
  if (grid.length != 9 || grid.any((row) => row.length != 9)) {
    return false;
  }

  for (var row = 0; row < 9; row++) {
    final values = grid[row].where((value) => value != 0).toList();
    if (values.any((value) => value < 1 || value > 9) ||
        values.toSet().length != values.length) {
      return false;
    }
  }

  for (var column = 0; column < 9; column++) {
    final values = [
      for (var row = 0; row < 9; row++) grid[row][column],
    ].where((value) => value != 0).toList();
    if (values.toSet().length != values.length) return false;
  }

  for (var boxRow = 0; boxRow < 9; boxRow += 3) {
    for (var boxColumn = 0; boxColumn < 9; boxColumn += 3) {
      final values = [
        for (var row = boxRow; row < boxRow + 3; row++)
          for (var column = boxColumn; column < boxColumn + 3; column++)
            grid[row][column],
      ].where((value) => value != 0).toList();
      if (values.toSet().length != values.length) return false;
    }
  }
  return true;
}

List<int> candidatesFor(SudokuGrid grid, int row, int column) {
  if (grid[row][column] != 0) return const [];
  final used = <int>{};
  used.addAll(grid[row].where((value) => value != 0));
  for (var index = 0; index < 9; index++) {
    if (grid[index][column] != 0) used.add(grid[index][column]);
  }
  final boxRow = row ~/ 3 * 3;
  final boxColumn = column ~/ 3 * 3;
  for (var currentRow = boxRow; currentRow < boxRow + 3; currentRow++) {
    for (
      var currentColumn = boxColumn;
      currentColumn < boxColumn + 3;
      currentColumn++
    ) {
      final value = grid[currentRow][currentColumn];
      if (value != 0) used.add(value);
    }
  }
  return [
    for (var value = 1; value <= 9; value++)
      if (!used.contains(value)) value,
  ];
}

SudokuGrid? solveSudoku(SudokuGrid grid, {bool randomize = false}) {
  if (!isValidGrid(grid)) return null;
  final board = copyGrid(grid);
  final random = Random();

  bool search() {
    var bestRow = -1;
    var bestColumn = -1;
    List<int>? bestOptions;
    for (var row = 0; row < 9; row++) {
      for (var column = 0; column < 9; column++) {
        if (board[row][column] != 0) continue;
        final options = candidatesFor(board, row, column);
        if (options.isEmpty) return false;
        if (bestOptions == null || options.length < bestOptions.length) {
          bestRow = row;
          bestColumn = column;
          bestOptions = options;
          if (options.length == 1) break;
        }
      }
      if (bestOptions?.length == 1) break;
    }
    final optionsForCell = bestOptions;
    if (optionsForCell == null) return true;
    if (randomize) optionsForCell.shuffle(random);

    for (final value in optionsForCell) {
      board[bestRow][bestColumn] = value;
      if (search()) return true;
    }
    board[bestRow][bestColumn] = 0;
    return false;
  }

  return search() ? board : null;
}

int countSolutions(SudokuGrid grid, {int limit = 2, Duration? budget}) {
  if (!isValidGrid(grid)) return 0;
  final board = copyGrid(grid);
  var count = 0;
  final stopwatch = budget == null ? null : (Stopwatch()..start());

  void search() {
    if (budget != null && stopwatch!.elapsed > budget) {
      throw TimeoutException('Search budget exceeded.');
    }
    if (count >= limit) return;
    var bestRow = -1;
    var bestColumn = -1;
    List<int>? bestOptions;
    for (var row = 0; row < 9; row++) {
      for (var column = 0; column < 9; column++) {
        if (board[row][column] != 0) continue;
        final options = candidatesFor(board, row, column);
        if (options.isEmpty) return;
        if (bestOptions == null || options.length < bestOptions.length) {
          bestRow = row;
          bestColumn = column;
          bestOptions = options;
          if (options.length == 1) break;
        }
      }
      if (bestOptions?.length == 1) break;
    }
    if (bestOptions == null) {
      count++;
      return;
    }
    for (final value in bestOptions) {
      board[bestRow][bestColumn] = value;
      search();
      board[bestRow][bestColumn] = 0;
      if (count >= limit) return;
    }
  }

  search();
  return count;
}

GeneratedPuzzle generatePuzzleForIsolate(String difficulty) =>
    generatePuzzle(difficulty);

SudokuGrid? solveSudokuForIsolate(SudokuGrid grid) => solveSudoku(grid);

/// Bounds CPU time in the worker itself rather than abandoning a running
/// isolate when an incomplete or contradictory photo is unusually expensive.
int countSolutionsForIsolate(SudokuGrid grid) {
  try {
    return countSolutions(grid, budget: const Duration(seconds: 4));
  } on TimeoutException {
    return -1;
  }
}
