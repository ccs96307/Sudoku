import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:still_sudoku/storage/game_record.dart';
import 'package:still_sudoku/storage/game_store.dart';
import 'package:still_sudoku/sudoku_engine.dart';

void main() {
  sqfliteFfiInit();
  late Directory temp;
  late GameStore db;
  Future<GameStore> open() => GameStore.open(
    factory: databaseFactoryFfi,
    path: '${temp.path}/games.db',
  );
  setUp(() async {
    temp = await Directory.systemTemp.createTemp('still-db-');
    db = await open();
  });
  tearDown(() async {
    await db.close();
    await temp.delete(recursive: true);
  });

  GameRecord record(
    String day, {
    String level = 'medium',
    bool done = false,
    bool revealed = false,
    int updated = 100,
  }) {
    final generated = dailyPuzzle(day, level);
    final grid = copyGrid(done ? generated.solution : generated.puzzle);
    final i = generated.puzzle.expand((r) => r).toList().indexOf(0);
    return GameRecord(
      info: GameInfo.generated(generated, day: day),
      grid: grid,
      givens: generated.puzzle,
      solution: generated.solution,
      updated: updated,
      selected: i,
      seconds: 172,
      favorite: true,
      pencil: true,
      notes: emptyNotes()..[i] = {2, 7},
      revealed: revealed,
      completedAt: done ? updated : null,
    );
  }

  test(
    'two days, restart, clock, marks and calendars stay independent',
    () async {
      await db.migrate(null);
      final first = record('2024-02-29');
      await db.save(first);
      await db.save(record('2024-03-01', done: true, updated: 150));
      await db.save(
        record(
          '2024-03-01',
          level: 'expert',
          done: true,
          revealed: true,
          updated: 200,
        ),
      );
      await db.close();
      db = await open();
      expect((await db.active())!.status, GameStatus.revealed);
      final old = (await db.daily('2024-02-29', 'medium'))!;
      expect(old.toRow(), first.toRow());
      expect(old.notes[old.selected], {2, 7});
      expect(
        (await db.month('2024-03', 'medium')).single.status,
        GameStatus.completed,
      );
      expect((await db.page(Shelf.completed)).single.updated, 150);
      expect(await db.page(Shelf.unfinished), hasLength(1));
      expect(await db.page(Shelf.favorites), hasLength(3));
      expect(await db.month('2038-01', 'easy'), isEmpty);
      expect(await db.page(Shelf.recent), hasLength(3));
    },
  );

  test('migrates a scanned draft with editable clues once', () async {
    final scan = blankGrid()..[0][2] = 5;
    final raw = jsonEncode({
      'customPuzzle': true,
      'grid': scan,
      'givens': scan,
      'solution': blankGrid(),
      'seconds': 29,
      'theme': 'paper-ink',
      'rapidEntry': false,
    });
    await db.migrate(raw);
    final game = (await db.active())!;
    expect(game.info.kind, GameKind.scan);
    expect(game.givens, blankGrid());
    expect(game.grid, scan);
    expect(game.seconds, 29);
    expect(jsonDecode((await db.setting('preferences'))!)['rapidEntry'], false);
    await db.save(record('2025-12-31'));
    await db.migrate(raw);
    expect((await db.active())!.info.day, '2025-12-31');
  });

  test(
    'keeps older originals; listing and paging never generate games',
    () async {
      final saved = record('2026-01-17');
      final row = saved.toRow()
        ..['version'] = 'v0'
        ..['id'] = 'daily:v0:2026-01-17:medium';
      await db.save(GameRecord.fromRow(row));
      for (var d = 1; d <= 24; d++) {
        if (d != 17) {
          await db.save(
            record(civilDate(DateTime.utc(2026, 1, d)), updated: d),
          );
        }
      }
      final old = (await db.daily('2026-01-17', 'medium'))!;
      expect(old.info.version, 'v0');
      expect(old.info.original, saved.info.original);
      expect(await db.page(Shelf.recent), hasLength(20));
      expect(await db.page(Shelf.recent, offset: 20), hasLength(4));
      expect(await db.month('2026-01', 'medium'), hasLength(24));
      await expectLater(db.save(saved), throwsA(isA<DatabaseException>()));
      expect((await db.daily('2026-01-17', 'medium'))!.info.version, 'v0');
    },
  );

  test('corrupt legacy saves cannot block a new game', () async {
    await db.migrate('{');
    expect(await db.active(), isNull);
    expect(await db.setting('migrated'), 'invalid');
    await db.save(record('2027-01-01'));
    expect((await db.active())!.seconds, 172);
  });

  test(
    'malformed state and reveal snapshots are rejected as format errors',
    () {
      final row = record('2028-02-29').toRow();
      for (final invalid in ['[]', '{}', 'null']) {
        expect(
          () => GameRecord.fromRow({...row, 'payload': invalid}),
          throwsFormatException,
        );
      }
      final data = jsonDecode(row['payload'] as String) as Map<String, dynamic>;
      data['beforeReveal'] = {'grid': []};
      expect(
        () => GameRecord.fromRow({...row, 'payload': jsonEncode(data)}),
        throwsFormatException,
      );
      expect(
        () => GameRecord.fromRow({...row, 'kind': 'bad'}),
        throwsFormatException,
      );
    },
  );

  test(
    'look-ahead distinguishes a full last page from an extra game',
    () async {
      for (var d = 1; d <= 20; d++) {
        await db.save(record(civilDate(DateTime.utc(2028, 1, d))));
      }
      expect(await db.page(Shelf.recent, lookAhead: true), hasLength(20));
      await db.save(record('2028-01-21'));
      expect(await db.page(Shelf.recent, lookAhead: true), hasLength(21));
    },
  );
}
