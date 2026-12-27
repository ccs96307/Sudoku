import 'dart:convert';
import 'dart:math';

import '../sudoku_engine.dart';

enum GameKind { practice, daily, manual, scan }

enum GameStatus { playing, completed, revealed }

enum Shelf { recent, unfinished, completed, favorites }

SudokuGrid blankGrid() => List.generate(9, (_) => List.filled(9, 0));
List<Set<int>> emptyNotes() => List.generate(81, (_) => <int>{});
String localId(GameKind kind) {
  final random = Random.secure();
  final nonce = List.generate(
    4,
    (_) => random.nextInt(1 << 24).toRadixString(16).padLeft(6, '0'),
  ).join();
  return '${kind.name}:$nonce';
}

String elapsedLabel(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

/// Immutable identity and the original puzzle never depend on a later generator.
class GameInfo {
  const GameInfo({
    required this.id,
    required this.kind,
    required this.original,
    required this.level,
    this.day,
    this.version = generatorVersion,
  });
  final String id;
  final GameKind kind;
  final SudokuGrid original;
  final String level;
  final String? day;
  final String version;

  bool get solver => kind == GameKind.manual || kind == GameKind.scan;

  factory GameInfo.generated(GeneratedPuzzle generated, {String? day}) =>
      GameInfo(
        id: generated.id,
        kind: day == null ? GameKind.practice : GameKind.daily,
        original: copyGrid(generated.puzzle),
        level: generated.difficulty,
        day: day,
      );

  factory GameInfo.custom([SudokuGrid? clues]) {
    final kind = clues == null ? GameKind.manual : GameKind.scan;
    return GameInfo(
      id: localId(kind),
      kind: kind,
      original: copyGrid(clues ?? blankGrid()),
      level: 'custom',
      version: 'input',
    );
  }
}

class GameRecord {
  GameRecord({
    required this.info,
    required this.grid,
    required this.givens,
    required this.solution,
    required this.notes,
    required this.updated,
    this.seconds = 0,
    this.selected = 40,
    this.pencil = false,
    this.favorite = false,
    this.draft = false,
    this.hints = 0,
    this.revealed = false,
    this.completedAt,
    this.beforeReveal,
    this.uncertain = const <int>{},
  });

  /// OCR warnings are cell indices, never photos or paths to private files.
  final Set<int> uncertain;
  final GameInfo info;
  final SudokuGrid grid;
  final SudokuGrid givens;
  final SudokuGrid solution;
  final List<Set<int>> notes;
  final int updated;
  final int seconds;
  final int selected;
  final bool pencil;
  final bool favorite;
  final bool draft;
  final int hints;
  final bool revealed;
  final int? completedAt;
  final Map<String, dynamic>? beforeReveal;

  bool get solved =>
      !draft &&
      grid.expand((r) => r).join() == solution.expand((r) => r).join();
  GameStatus get status => !solved
      ? GameStatus.playing
      : revealed
      ? GameStatus.revealed
      : GameStatus.completed;

  Map<String, Object?> toRow() => {
    'id': info.id,
    'kind': info.kind.name,
    'level': info.level,
    'day': info.day,
    'version': info.version,
    'updated': updated,
    'seconds': seconds,
    'status': status.name,
    'favorite': favorite ? 1 : 0,
    'original': _encode(info.original),
    'payload': jsonEncode({
      'grid': _encode(grid),
      'givens': _encode(givens),
      'solution': _encode(solution),
      'notes': [for (final marks in notes) marks.toList()..sort()],
      'selected': selected,
      'pencil': pencil,
      'draft': draft,
      'hints': hints,
      'revealed': revealed,
      'completedAt': completedAt,
      if (beforeReveal != null) 'beforeReveal': beforeReveal,
      if (uncertain.isNotEmpty) 'uncertain': uncertain.toList()..sort(),
    }),
  };

  factory GameRecord.fromRow(Map<String, Object?> row) {
    try {
      return GameRecord._decode(row);
    } on TypeError {
      throw const FormatException('Wrong type in game data.');
    } on ArgumentError {
      throw const FormatException('Unknown game kind.');
    }
  }

  factory GameRecord._decode(Map<String, Object?> row) {
    final data = jsonDecode(row['payload'] as String) as Map<String, dynamic>;
    final info = GameInfo(
      id: row['id'] as String,
      kind: GameKind.values.byName(row['kind'] as String),
      original: decodeGrid(row['original']),
      level: row['level'] as String,
      day: row['day'] as String?,
      version: row['version'] as String,
    );
    final game = GameRecord(
      info: info,
      grid: decodeGrid(data['grid']),
      givens: decodeGrid(data['givens']),
      solution: decodeGrid(data['solution']),
      notes: decodeNotes(data['notes']),
      updated: row['updated'] as int,
      seconds: (row['seconds'] as int).clamp(0, 1 << 40),
      selected: (data['selected'] as int).clamp(0, 80),
      pencil: data['pencil'] == true,
      favorite: row['favorite'] == 1,
      draft: data['draft'] == true,
      hints: data['hints'] as int,
      revealed: data['revealed'] == true,
      completedAt: data['completedAt'] as int?,
      beforeReveal: data['beforeReveal'] as Map<String, dynamic>?,
      uncertain: info.kind == GameKind.scan && data['uncertain'] is List
          ? (data['uncertain'] as List)
                .whereType<int>()
                .where((i) => i >= 0 && i < 81)
                .toSet()
          : const <int>{},
    );
    game._validate();
    return game;
  }

  void _validate() {
    if (info.kind == GameKind.daily && !validDate(info.day ?? '')) {
      throw const FormatException('Invalid daily date.');
    }
    if (beforeReveal != null) {
      decodeGrid(beforeReveal!['grid']);
    }
    if (!info.solver && !levels.contains(info.level)) {
      throw const FormatException('Unknown difficulty.');
    }
    if (draft) {
      if (!info.solver ||
          givens.any((row) => row.any((n) => n != 0)) ||
          solution.any((row) => row.any((n) => n != 0))) {
        throw const FormatException('Invalid draft.');
      }
      return;
    }
    if (!isValidGrid(solution) ||
        solution.any((r) => r.contains(0)) ||
        !isValidGrid(givens) ||
        (!info.solver && _encode(info.original) != _encode(givens))) {
      throw const FormatException('Invalid solution or givens.');
    }
    for (var i = 0; i < 81; i++) {
      final r = i ~/ 9, c = i % 9;
      final clue = givens[r][c];
      if (clue != 0 && (clue != solution[r][c] || clue != grid[r][c])) {
        throw const FormatException('Inconsistent givens.');
      }
    }
  }

  /// One-time migration of the former single SharedPreferences slot.
  /// Legacy daily boards have different generation rules; keep them in the
  /// library without claiming a V1 calendar slot.
  factory GameRecord.legacy(Map<String, dynamic> data) {
    final grid = decodeGrid(data['grid']);
    final draft = data['customPuzzle'] == true;
    final oldGivens = decodeGrid(data['givens']);
    final scanned = draft && oldGivens.any((row) => row.any((v) => v != 0));
    final kind = scanned
        ? GameKind.scan
        : draft
        ? GameKind.manual
        : GameKind.practice;
    final updated = (data['savedAt'] as num?)?.toInt() ?? 0;
    final level = levels.contains(data['difficulty'])
        ? data['difficulty'] as String
        : 'medium';
    final info = GameInfo(
      id: 'legacy:$updated',
      kind: kind,
      original: draft ? copyGrid(grid) : copyGrid(oldGivens),
      day: validDate(data['dailyDate']?.toString() ?? '')
          ? data['dailyDate'] as String
          : null,
      level: draft ? 'custom' : level,
      version: 'legacy',
    );
    final game = GameRecord(
      info: info,
      grid: grid,
      givens: draft ? blankGrid() : oldGivens,
      solution: draft ? blankGrid() : decodeGrid(data['solution']),
      notes: decodeNotes(data['notes']),
      updated: updated,
      seconds: ((data['seconds'] as num?)?.toInt() ?? 0).clamp(0, 1 << 40),
      selected: ((data['selected'] as num?)?.toInt() ?? 40).clamp(0, 80),
      hints: (data['hintsUsed'] as num?)?.toInt() ?? 0,
      draft: draft,
      revealed: data['usedSolve'] == true,
    );
    game._validate();
    return game;
  }

  static String _encode(SudokuGrid grid) => grid.expand((row) => row).join();
  static SudokuGrid decodeGrid(dynamic encoded) {
    if (encoded is String && RegExp(r'^[0-9]{81}$').hasMatch(encoded)) {
      return rows(encoded.codeUnits.map((c) => c - 48).toList());
    }
    if (encoded is List &&
        encoded.length == 9 &&
        encoded.every(
          (r) =>
              r is List &&
              r.length == 9 &&
              r.every((v) => v is int && v >= 0 && v <= 9),
        )) {
      return [for (final row in encoded) List<int>.from(row as List)];
    }
    throw const FormatException('Invalid Sudoku grid.');
  }

  static List<Set<int>> decodeNotes(dynamic values) {
    if (values is! List || values.length != 81) return emptyNotes();
    return [
      for (final cell in values)
        if (cell is List)
          cell.whereType<int>().where((v) => v >= 1 && v <= 9).toSet()
        else
          <int>{},
    ];
  }
}
