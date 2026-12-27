import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'game_record.dart';

class GameSummary {
  GameSummary(Map<String, Object?> row)
    : id = row['id'] as String,
      kind = GameKind.values.byName(row['kind'] as String),
      level = row['level'] as String,
      day = row['day'] as String?,
      updated = row['updated'] as int,
      seconds = row['seconds'] as int,
      favorite = row['favorite'] == 1,
      status = GameStatus.values.byName(row['status'] as String);
  final String id;
  final GameKind kind;
  final String level;
  final String? day;
  final int updated;
  final int seconds;
  final bool favorite;
  final GameStatus status;
}

/// A row is created only when a player opens a puzzle. Calendar browsing
/// queries metadata only and never materializes a month of grids.
class GameStore {
  GameStore._(this._db);
  final Database _db;
  static const _columns = [
    'id',
    'day',
    'level',
    'kind',
    'updated',
    'status',
    'seconds',
    'favorite',
  ];

  static Future<GameStore> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final engine = factory ?? databaseFactory;
    final location =
        path ?? '${await engine.getDatabasesPath()}/still-sudoku.db';
    final db = await engine.openDatabase(
      location,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute('''CREATE TABLE games (
          id TEXT PRIMARY KEY, kind TEXT NOT NULL, level TEXT NOT NULL,
          day TEXT, version TEXT NOT NULL, original TEXT NOT NULL,
          updated INTEGER NOT NULL, seconds INTEGER NOT NULL, status TEXT NOT NULL,
          favorite INTEGER NOT NULL, payload TEXT NOT NULL)''');
          await db.execute(
            "CREATE UNIQUE INDEX calendar ON games(day,level) WHERE kind='daily'",
          );
          await db.execute('CREATE INDEX recent ON games(updated DESC, id)');
          await db.execute(
            'CREATE TABLE settings (name TEXT PRIMARY KEY, value TEXT NOT NULL)',
          );
        },
      ),
    );
    return GameStore._(db);
  }

  Future<void> close() => _db.close();

  Future<String?> setting(String key) async {
    final rows = await _db.query(
      'settings',
      where: 'name = ?',
      whereArgs: [key],
    );
    return rows.firstOrNull?['value'] as String?;
  }

  Future<void> putSetting(String key, String value) => _set(_db, key, value);

  static Future<void> _set(
    DatabaseExecutor db,
    String key,
    String value,
  ) async {
    await db.insert('settings', {
      'name': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> save(GameRecord record) {
    final row = record.toRow();
    return _db.transaction((txn) async {
      // Never replace a different day's row or the original puzzle on update.
      final mutable = Map<String, Object?>.of(row)
        ..removeWhere(
          (key, _) => const {
            'id',
            'kind',
            'level',
            'day',
            'version',
            'original',
          }.contains(key),
        );
      final updated = await txn.update(
        'games',
        mutable,
        where: 'id = ?',
        whereArgs: [record.info.id],
      );
      if (updated == 0) await txn.insert('games', row);
      await _set(txn, 'active', record.info.id);
    });
  }

  Future<void> migrate(String? raw) async {
    if (await setting('migrated') != null) return;
    GameRecord? game;
    Map<String, dynamic>? legacy;
    if (raw != null) {
      try {
        legacy = jsonDecode(raw) as Map<String, dynamic>;
        game = GameRecord.legacy(legacy);
      } on Object {
        // Keep the old preference untouched for recovery; don't block startup.
      }
    }
    await _db.transaction((txn) async {
      if (game != null && (await txn.query('games', limit: 1)).isEmpty) {
        await txn.insert('games', game.toRow());
        await _set(txn, 'active', game.info.id);
        await _set(
          txn,
          'preferences',
          jsonEncode({
            'theme': legacy?['theme'],
            'rapidEntry': legacy?['rapidEntry'] != false,
          }),
        );
      }
      await _set(
        txn,
        'migrated',
        raw != null && game == null ? 'invalid' : '1',
      );
    });
  }

  Future<GameRecord?> _read(String where, List<Object?> args) async {
    final rows = await _db.query(
      'games',
      where: where,
      whereArgs: args,
      limit: 1,
    );
    return rows.isEmpty ? null : GameRecord.fromRow(rows.single);
  }

  Future<GameRecord?> byId(String id) => _read('id = ?', [id]);

  Future<GameRecord?> active() async {
    final id = await setting('active');
    if (id == null) return null;
    return byId(id);
  }

  Future<GameRecord?> lastMode({required bool solver}) async {
    final rows = await _db.query(
      'games',
      where: solver ? "kind IN ('manual', 'scan')" : "kind = 'practice'",
      orderBy: "CASE status WHEN 'playing' THEN 0 ELSE 1 END, updated DESC, id",
      limit: 1,
    );
    return rows.isEmpty ? null : GameRecord.fromRow(rows.single);
  }

  Future<GameRecord?> daily(String day, String level) =>
      _read("kind = 'daily' AND day = ? AND level = ?", [day, level]);

  Future<List<GameSummary>> month(String yearMonth, String level) async {
    final rows = await _db.query(
      'games',
      columns: _columns,
      where: "kind = 'daily' AND day BETWEEN ? AND ? AND level = ?",
      whereArgs: ['$yearMonth-01', '$yearMonth-31', level],
    );
    return rows.map(GameSummary.new).toList();
  }

  static const pageSize = 20;

  Future<List<GameSummary>> page(
    Shelf shelf, {
    int offset = 0,
    bool lookAhead = false,
  }) async {
    final filter = switch (shelf) {
      Shelf.recent => null,
      Shelf.unfinished => "status = 'playing'",
      Shelf.completed => "status = 'completed'",
      Shelf.favorites => 'favorite = 1',
    };
    final result = await _db.query(
      'games',
      columns: _columns,
      where: filter,
      orderBy: 'updated DESC, id',
      limit: pageSize + (lookAhead ? 1 : 0),
      offset: offset,
    );
    return result.map(GameSummary.new).toList();
  }
}
