import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:still_sudoku/storage/game_record.dart';
import 'package:still_sudoku/storage/game_store.dart';
import 'package:still_sudoku/sudoku_app.dart';
import 'package:still_sudoku/sudoku_engine.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('offline journey across leap day and cold DB reopen', (
    tester,
  ) async {
    // This process never opens or deletes the user's production database.
    final path =
        '${await getDatabasesPath()}/acceptance-${DateTime.now().microsecondsSinceEpoch}.db';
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
          home: SudokuHome(now: () => now, store: store),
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
    await tester.pumpWidget(const SizedBox.shrink());
    await pump();
  });
}
