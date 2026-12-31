import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:still_sudoku/puzzle_scanner.dart';
import 'package:still_sudoku/scan/photo.dart';
import 'package:still_sudoku/storage/game_record.dart';
import 'package:still_sudoku/storage/game_store.dart';
import 'package:still_sudoku/sudoku_app.dart';
import 'package:still_sudoku/sudoku_engine.dart';

import 'printed_grid.dart';

/// Replace only the system photo picker. Decode, OCR, UI and storage are real.
class _PrintedPuzzle extends Fake implements PuzzleScanner {
  _PrintedPuzzle(this.grid);
  final SudokuGrid grid;

  @override
  Future<PhotoCapture?> pick(ImageSource source) async {
    final bytes = printedGrid(grid);
    final scan = await recognizeSudoku(bytes);
    if (scan == null) throw StateError('Printed grid was not recognized');
    return (bytes: bytes, scan: scan);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('offline journey across leap day and cold DB reopen', (
    tester,
  ) async {
    // This process never opens or deletes the user's production database.
    final path =
        '${await getDatabasesPath()}/acceptance-${DateTime.now().microsecondsSinceEpoch}.db';
    final example = dailyPuzzle('2026-12-28', 'hard');
    final scanner = _PrintedPuzzle(example.puzzle);
    var store = await GameStore.open(path: path);
    var now = DateTime(2028, 2, 29, 23, 59, 59);
    await store.putSetting(
      'preferences',
      jsonEncode({'zh': false, 'rapidEntry': true}),
    );
    addTearDown(() async {
      await store.close();
      await deleteDatabase(path);
    });

    Future<void> pump([int millis = 270]) async {
      await tester.pump(Duration(milliseconds: millis));
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 20),
      );
    }

    Future<void> tap(Key key) async {
      final target = find.byKey(key);
      expect(target, findsOneWidget, reason: 'Missing $key');
      await tester.ensureVisible(target);
      await tester.tap(target);
      await pump();
    }

    Future<void> launch() async {
      await tester.pumpWidget(
        MaterialApp(
          home: SudokuHome(now: () => now, store: store, scanner: scanner),
        ),
      );
      await pump(580);
      expect(find.byKey(const Key('clock')), findsOneWidget);
    }

    Future<void> reopen() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await pump();
      await store.close();
      store = await GameStore.open(path: path);
      await launch();
    }

    Future<GameRecord> current() async => (await store.active())!;
    await launch();
    final practice = await current();
    expect(practice.info.kind, GameKind.practice);
    expect(await store.page(Shelf.recent), hasLength(1));
    await tap(const Key('favorite'));
    await tap(const ValueKey(Icons.edit_note_rounded));
    await tap(const Key('digit-5'));
    await tap(Key('cell-${practice.selected}'));
    await pump(1150);
    await tap(const Key('mode-daily'));
    expect(await store.page(Shelf.recent), hasLength(1));
    await tap(const Key('play-today'));
    final leap = await current();
    expect(leap.info.id, 'daily:v1:2028-02-29:medium');
    expect(leap.info.original, dailyPuzzle('2028-02-29', 'medium').puzzle);
    await tap(const ValueKey(Icons.lightbulb_outline_rounded));
    await tap(const Key('favorite'));
    final started = await current();
    expect(started.hints, 1);
    expect(started.grid, isNot(leap.grid));
    now = DateTime(2028, 3, 1, 0, 0, 1);
    await pump(1150);
    expect(find.textContaining('2028-02-29'), findsOneWidget);
    await tap(const Key('mode-daily'));
    await tap(const Key('play-today'));
    expect((await current()).info.day, '2028-03-01');
    await tap(const Key('mode-daily'));
    expect(
      tester.widget<InkWell>(find.byKey(const Key('day-2028-03-02'))).onTap,
      isNull,
    );
    await tester.tap(find.byTooltip('Previous month'));
    await pump();
    await tap(const Key('day-2028-02-29'));
    expect((await current()).grid, started.grid);
    await tap(const Key('solve'));
    expect((await current()).status, GameStatus.revealed);
    expect(await store.page(Shelf.completed), isEmpty);
    await reopen();
    expect((await current()).status, GameStatus.revealed);
    await tap(const ValueKey(Icons.undo_rounded));
    expect((await current()).grid, started.grid);
    expect((await current()).status, GameStatus.playing);

    // Exercise the normal final move separately from "show solution".
    final row = started.toRow();
    final data = jsonDecode(row['payload'] as String) as Map<String, dynamic>;
    final solution = started.solution.expand((r) => r).toList();
    final remaining = started.grid.expand((r) => r).toList().indexOf(0);
    final digit = solution[remaining];
    solution[remaining] = 0;
    data['grid'] = solution.join();
    row['payload'] = jsonEncode(data);
    await tester.pumpWidget(const SizedBox.shrink());
    await pump();
    await store.save(GameRecord.fromRow(row));
    await launch();
    await tap(Key('digit-$digit'));
    await tap(Key('cell-$remaining'));
    final completed = await current();
    expect(completed.status, GameStatus.completed);
    expect(completed.completedAt, isNotNull);
    expect(completed.grid, completed.solution);
    expect(await store.page(Shelf.completed), hasLength(1));

    await tap(const Key('library'));
    await tap(const Key('shelf-favorites'));
    await tap(Key(practice.info.id));
    final resumed = await current();
    expect(resumed.notes[practice.selected], {5});
    expect(resumed.pencil, isTrue);
    expect(resumed.favorite, isTrue);
    expect(resumed.seconds, greaterThan(0));
    await tap(const Key('solve'));
    await reopen();
    await tap(const ValueKey(Icons.undo_rounded));
    expect((await current()).pencil, isTrue);
    expect((await current()).notes[practice.selected], {5});
    await tap(const Key('mode-manual'));
    expect((await current()).grid, blankGrid());
    await tap(const Key('digit-8'));
    await tap(const Key('cell-0'));
    await tap(const Key('cell-1'));
    await tap(const Key('solve'));
    expect(find.text('Check the highlighted clues.'), findsOneWidget);
    await tap(const ValueKey(Icons.backspace_outlined));
    await tap(const Key('solve'));
    expect(find.text('Multiple solutions. Add more clues.'), findsOneWidget);
    await tap(const Key('settings'));
    await tap(const Key('language'));
    await tap(const Key('keep-settings'));
    await reopen();
    expect(find.text('拍照辨識'), findsOneWidget);
    expect((await current()).grid[0][0], 8);
    await tap(const Key('mode-practice'));
    await tap(const Key('primary-mode-action'));
    await tap(const Key('choose-expert'));
    expect((await current()).info.level, 'expert');
    expect(await store.page(Shelf.favorites), hasLength(2));

    // Scan, correct one clue and prove the answer isn't shown until Solve.
    await tap(const Key('mode-manual'));
    await tap(const Key('scan'));
    await tap(const Key('choose-photo'));
    final deadline = DateTime.now().add(const Duration(seconds: 35));
    while (find.byKey(const Key('compare-photo')).evaluate().isEmpty &&
        DateTime.now().isBefore(deadline)) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.byKey(const Key('compare-photo')), findsOneWidget);
    final scanned = await current();
    expect(scanned.info.kind, GameKind.scan);
    expect(scanned.draft, isTrue);
    expect(scanned.grid, example.puzzle);
    expect(scanned.solution, blankGrid());
    await tap(const Key('cell-1'));
    await tap(const Key('digit-6'));
    expect((await current()).grid[0][1], 6);
    await tap(const Key('solve'));
    expect((await current()).draft, isTrue);
    await tap(const Key('cell-1'));
    await tap(const Key('digit-4'));
    await reopen();
    expect(find.byKey(const Key('compare-photo')), findsNothing);
    expect((await current()).grid, example.puzzle);
    await tap(const Key('solve'));
    expect((await current()).grid, example.solution);
    expect((await current()).status, GameStatus.revealed);
    await reopen();
    await tap(const ValueKey(Icons.undo_rounded));
    expect((await current()).draft, isTrue);
    expect((await current()).grid, example.puzzle);
    await tester.pumpWidget(const SizedBox.shrink());
    await pump();
  });

  testWidgets('remove only the private photo copy', (tester) async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    final scratch = await Directory.systemTemp.createTemp('still-scan-test-');
    final keep = File('${scratch.path}/keep');
    final copy = File('${scratch.path}/photo.png');
    addTearDown(() async {
      if (await scratch.exists()) await scratch.delete(recursive: true);
    });
    await keep.writeAsString('unrelated');
    await copy.writeAsBytes([0, 1, 2]);
    await discardPickerCopies([copy.path, copy.path]);
    expect(await copy.exists(), isFalse);
    expect(await keep.readAsString(), 'unrelated');
  });
}
