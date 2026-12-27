import 'package:flutter_test/flutter_test.dart';
import 'package:still_sudoku/generator/random.dart';
import 'package:still_sudoku/generator/rating.dart';
import 'package:still_sudoku/sudoku_engine.dart';

void main() {
  const golden = {
    'daily:v1:2024-01-01:easy':
        '800000369060408520120030800032010045506000100410259600090100050601007008070503010',
    'daily:v1:2024-01-01:medium':
        '006087001700000290020000006000890600074060000050000083930000000400935000160020039',
    'daily:v1:2024-01-01:hard':
        '000640900081030006009000057000018000000206009640000071000000003106000002900700500',
    'daily:v1:2024-01-01:expert':
        '040050001000216000080009023026001004000000705079000102000003800800090037000040000',
    'daily:v1:2024-02-29:easy':
        '980500002315780046200940853060020000801000300400190060008009000040308291509004600',
    'daily:v1:2024-02-29:medium':
        '090700000006420050040803607750000004610000270904002000008300000000617843400008006',
    'daily:v1:2024-02-29:hard':
        '010830090290401600080900054001000400600100807040008000508020041000500006000304075',
    'daily:v1:2024-02-29:expert':
        '002516000001003000300420005579000304020739006000100920000800031080050700000304068',
  };
  test('fixed V1 daily grids including leap day', () {
    expect(seedFor('hello'), 0x4f9f2cab);
    for (final entry in golden.entries) {
      final parts = entry.key.split(':');
      final result = dailyPuzzle(parts[2], parts[3]);
      expect(result.id, entry.key);
      expect(result.puzzle.expand((r) => r).join(), entry.value);
      expect(countSolutions(result.puzzle), 1);
    }
    expect(() => dailyPuzzle('2025-02-29', 'hard'), throwsArgumentError);
    expect(() => dailyPuzzle('2026-04-31', 'easy'), throwsArgumentError);
    expect(() => dailyPuzzle('2026-01-01', 'random'), throwsArgumentError);
  });
  test('every fallback and practice level has the promised techniques', () {
    for (final level in levels) {
      for (final encoded in fallbackBoards[level]!) {
        final cells = encoded.codeUnits.map((v) => v - 48).toList();
        expect(countSolutions(rows(cells)), 1);
        expect(rateUnique(cells).level, level);
      }
      final games = [
        generatePuzzle(level),
        generatePuzzle(level),
        fallbackPuzzle('fallback', level, PuzzleRandom(151)),
      ];
      expect(games.map((game) => game.id).toSet(), hasLength(3));
      for (final game in games) {
        expect(countSolutions(game.puzzle), 1);
        expect(rateUnique(game.puzzle.expand((r) => r).toList()).level, level);
        expect(solveSudoku(game.puzzle), game.solution);
      }
    }
  });
}
