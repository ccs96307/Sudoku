import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'storage/game_record.dart';
import 'storage/game_store.dart';
import 'ui/calendar_sheet.dart';
import 'ui/labels.dart';
import 'ui/library_sheet.dart';
import 'puzzle_scanner.dart';
import 'sudoku_engine.dart';
import 'theme_palette.dart';

GeneratedPuzzle _generate(({String? day, String level}) request) =>
    request.day == null
    ? generatePuzzle(request.level)
    : dailyPuzzle(request.day!, request.level);

class SudokuApp extends StatelessWidget {
  const SudokuApp({super.key});

  @override
  Widget build(BuildContext context) =>
      const MaterialApp(debugShowCheckedModeBanner: false, home: SudokuHome());
}

class _Snapshot {
  const _Snapshot({
    required this.grid,
    required this.givens,
    required this.solution,
    required this.notes,
    required this.customPuzzle,
  });
  final SudokuGrid grid;
  final SudokuGrid givens;
  final SudokuGrid solution;
  final List<Set<int>> notes;
  final bool customPuzzle;
}

class SudokuHome extends StatefulWidget {
  const SudokuHome({this.store, this.now, super.key});
  final GameStore? store;
  final DateTime Function()? now;

  @override
  State<SudokuHome> createState() => _SudokuHomeState();
}

class _SudokuHomeState extends State<SudokuHome> with WidgetsBindingObserver {
  static const _storageKey = 'still_sudoku_state_v1';
  final _prefs = SharedPreferencesAsync();
  final _focusNode = FocusNode();
  final _imagePicker = ImagePicker();
  SudokuPalette _palette = SudokuPalette.all.first;
  SudokuGrid _grid = List.generate(9, (_) => List.filled(9, 0));
  SudokuGrid _givens = List.generate(9, (_) => List.filled(9, 0));
  SudokuGrid _solution = List.generate(9, (_) => List.filled(9, 0));
  List<Set<int>> _notes = List.generate(81, (_) => <int>{});
  final List<_Snapshot> _history = [];
  int _selected = 40;
  int _seconds = 0;
  int? _armedDigit;
  String _difficulty = 'medium';
  bool _rapidEntry = true;
  bool _pencil = false;
  bool _customPuzzle = false;
  bool _busy = false;
  bool _loaded = false;
  Timer? _timer;
  GameStore? _store;
  GameInfo? _info;
  bool _favorite = false;
  bool _foreground = true;
  bool _modal = false;
  bool _saveFailed = false;
  bool _startupFailed = false;
  bool _usedSolve = false;
  bool _zh =
      WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'zh';
  int _hintsUsed = 0;
  int? _completedAt;
  Map<String, dynamic>? _beforeReveal;
  Future<void> _saveQueue = Future<void>.value();
  String? _message;
  late String _today;
  DateTime _now() => widget.now?.call() ?? DateTime.now();
  Labels get t => Labels(_zh);
  bool get _isSolved =>
      !_customPuzzle &&
      _info != null &&
      _grid.every((r) => !r.contains(0)) &&
      _grid.asMap().entries.every(
        (row) => row.value.asMap().entries.every(
          (cell) => cell.value == _solution[row.key][cell.key],
        ),
      );
  bool get _canPlay => _loaded && !_busy && !_modal && _info != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _today = civilDate(_now());
    unawaited(_restore());
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_foreground) return;
      _checkDate();
      if (!_canPlay || _isSolved) return;
      setState(() => _seconds++);
      if (_seconds % 5 == 0) unawaited(_save());
    });
  }

  void _checkDate() {
    final today = civilDate(_now());
    if (today != _today) setState(() => _today = today);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) {
      _checkDate();
    } else if (_canPlay) {
      unawaited(_save());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    if (_canPlay) unawaited(_save());
    if (widget.store == null) {
      final db = _store;
      if (db != null) unawaited(_saveQueue.then((_) => db.close()));
    }
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    try {
      final db = widget.store ?? _store ?? await GameStore.open();
      if (!mounted) {
        if (widget.store == null) await db.close();
        return;
      }
      _store = db;
      if (await db.setting('migrated') == null) {
        await db.migrate(
          widget.store == null ? await _prefs.getString(_storageKey) : null,
        );
      }
      final settings = await db.setting('preferences');
      if (settings != null) {
        try {
          final values = jsonDecode(settings) as Map<String, dynamic>;
          _palette = SudokuPalette.byId(
            values['theme'] as String? ?? 'midnight-garden',
          );
          _rapidEntry = values['rapidEntry'] != false;
          _zh = values['zh'] as bool? ?? _zh;
        } on Object {
          // An unreadable preference should not invalidate a playable puzzle.
        }
      }
      GameRecord? current;
      try {
        current = await db.active();
      } on FormatException {
        _message = t.loadError;
      }
      if (!mounted) return;
      if (current != null) {
        _adopt(current);
      } else {
        await _openGenerated(_difficulty);
      }
      if (mounted) setState(() => _loaded = true);
    } on Object {
      if (mounted) setState(() => _startupFailed = true);
    }
  }

  Future<void> _savePreferences() async {
    try {
      await _store!.putSetting(
        'preferences',
        jsonEncode({
          'theme': _palette.id,
          'rapidEntry': _rapidEntry,
          'zh': _zh,
        }),
      );
    } on Object {
      if (mounted) setState(() => _message = t.saveError);
    }
  }

  GameRecord _record() => GameRecord(
    info: _info!,
    grid: copyGrid(_grid),
    givens: copyGrid(_givens),
    solution: copyGrid(_solution),
    notes: [for (final marks in _notes) Set.of(marks)],
    updated: _now().millisecondsSinceEpoch,
    seconds: _seconds,
    selected: _selected,
    pencil: _pencil,
    favorite: _favorite,
    draft: _customPuzzle,
    hints: _hintsUsed,
    revealed: _usedSolve,
    completedAt: _completedAt,
    beforeReveal: _beforeReveal,
  );

  Future<void> _save() {
    if (_info == null || _store == null) return _saveQueue;
    final record = _record();
    _saveQueue = _saveQueue
        .then((_) => _store!.save(record))
        .then((_) {
          if (mounted && _saveFailed) setState(() => _saveFailed = false);
        })
        .catchError((Object error) {
          if (mounted) setState(() => _saveFailed = true);
        });
    return _saveQueue;
  }

  void _adopt(GameRecord game, {String? message}) {
    setState(() {
      _info = game.info;
      _grid = copyGrid(game.grid);
      _givens = copyGrid(game.givens);
      _solution = copyGrid(game.solution);
      _customPuzzle = game.draft;
      _notes = game.notes;
      _history.clear();
      _seconds = game.seconds;
      _selected = game.selected;
      _pencil = game.pencil;
      _armedDigit = null;
      _favorite = game.favorite;
      _usedSolve = game.revealed;
      _hintsUsed = game.hints;
      _completedAt = game.completedAt;
      _beforeReveal = game.beforeReveal;
      if (levels.contains(game.info.level)) _difficulty = game.info.level;
      _message =
          message ??
          (_isSolved ? (_usedSolve ? t.solved : t.completed) : t.saved);
    });
  }

  Future<void> _switchGame(
    Future<GameRecord> Function() prepare, {
    String? message,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (_info != null) {
        await _save();
        if (!mounted || _saveFailed) return;
      }
      final game = await prepare();
      if (!mounted) return;
      await _store!.save(game);
      if (mounted) _adopt(game, message: message);
    } on Object {
      if (mounted) {
        setState(() {
          _message = t.loadError;
          _startupFailed = _info == null;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<GameRecord> _generated(String level, {String? day}) async {
    if (day != null) {
      final saved = await _store!.daily(day, level);
      if (saved != null) return saved;
    }
    final generated = await compute(_generate, (day: day, level: level));
    return GameRecord(
      info: GameInfo.generated(generated, day: day),
      grid: copyGrid(generated.puzzle),
      givens: generated.puzzle,
      solution: generated.solution,
      notes: emptyNotes(),
      updated: _now().millisecondsSinceEpoch,
      selected: generated.puzzle.expand((r) => r).toList().indexOf(0),
    );
  }

  Future<void> _openGenerated(String level, {String? day}) => _switchGame(
    () => _generated(level, day: day),
    message: day == null ? t('A fresh grid, just for you.', '新的一局，慢慢來。') : null,
  );

  GameRecord _custom([SudokuGrid? clues]) => GameRecord(
    info: GameInfo.custom(clues),
    grid: copyGrid(clues ?? blankGrid()),
    givens: blankGrid(),
    solution: blankGrid(),
    notes: emptyNotes(),
    draft: true,
    updated: _now().millisecondsSinceEpoch,
    selected: 0,
  );

  Future<void> _startCustomPuzzle() =>
      _switchGame(() async => _custom(), message: t.blank);

  Future<void> _resumeMode(bool solver) async {
    if (!_canPlay) return;
    if (solver && _info!.solver) return;
    if (!solver && _info!.kind == GameKind.practice) {
      await _showDifficulty();
      return;
    }
    await _switchGame(() async {
      final last = await _store!.lastMode(solver: solver);
      if (last != null) return last;
      if (solver) return _custom();
      return _generated(_difficulty);
    });
  }

  Future<T?> _sheet<T>(Widget child, {bool tall = false}) async {
    if (!_canPlay) return null;
    _modal = true;
    try {
      await _save();
      if (!mounted || _saveFailed) return null;
      return await showModalBottomSheet<T>(
        context: context,
        useSafeArea: true,
        showDragHandle: true,
        isScrollControlled: true,
        backgroundColor: _palette.panel,
        constraints: const BoxConstraints(maxWidth: 540),
        builder: (context) => Theme(
          data: _theme,
          child: SafeArea(
            top: false,
            child: tall
                ? SizedBox(
                    height: MediaQuery.sizeOf(context).height * .76,
                    child: child,
                  )
                : child,
          ),
        ),
      );
    } finally {
      _modal = false;
    }
  }

  Future<void> _calendar() async {
    final choice = await _sheet<DailyChoice>(
      CalendarSheet(
        store: _store!,
        labels: t,
        now: _now,
        initialDay: _info?.day,
        initialLevel: _difficulty,
      ),
    );
    if (mounted &&
        choice != null &&
        choice.day.compareTo(civilDate(_now())) <= 0) {
      await _openGenerated(choice.level, day: choice.day);
    }
  }

  Future<void> _library() async {
    final id = await _sheet<String>(
      LibrarySheet(store: _store!, labels: t),
      tall: true,
    );
    if (!mounted || id == null) return;
    await _switchGame(() async {
      final record = await _store!.byId(id);
      if (record == null) throw const FormatException('Missing game.');
      return record;
    });
  }

  Future<void> _scanPuzzle() async {
    if (_busy) return;
    if (kIsWeb) {
      setState(
        () => _message = 'Photo scanning is available in the mobile app.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _message = 'Opening camera…';
    });
    try {
      final photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 100,
      );
      if (photo == null) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      if (!mounted) return;
      setState(() => _message = 'Crop the Sudoku board into the square.');
      final cropped = await ImageCropper().cropImage(
        sourcePath: photo.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressFormat: ImageCompressFormat.png,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Sudoku board',
            lockAspectRatio: true,
            initAspectRatio: CropAspectRatioPreset.square,
          ),
          IOSUiSettings(
            title: 'Crop Sudoku board',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
          ),
        ],
      );
      if (cropped == null) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      if (!mounted) return;
      setState(() => _message = 'Reading the clues…');
      final scannedGrid = await recognizeSudoku(cropped.path);
      final clues = scannedGrid
          .expand((row) => row)
          .where((v) => v != 0)
          .length;
      if (clues == 0) {
        throw const FormatException(
          'No digits detected. Try a clearer, tightly cropped photo.',
        );
      }
      if (!mounted) return;
      setState(() => _busy = false);
      final confirmedGrid = await showDialog<SudokuGrid>(
        context: context,
        builder: (_) => PuzzleScanReview(initialGrid: scannedGrid),
      );
      if (!mounted || confirmedGrid == null) return;
      await _switchGame(
        () async => _custom(confirmedGrid),
        message: isValidGrid(confirmedGrid) ? t.blank : t.check,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = error is FormatException
            ? error.message
            : 'Could not scan this photo. Try again with a clearer image.';
      });
    }
  }

  bool _hasConflictAt(int row, int column) {
    final value = _grid[row][column];
    if (value == 0) return false;
    for (var index = 0; index < 9; index++) {
      if (index != column && _grid[row][index] == value) return true;
      if (index != row && _grid[index][column] == value) return true;
    }
    final boxRow = row ~/ 3 * 3;
    final boxColumn = column ~/ 3 * 3;
    for (var currentRow = boxRow; currentRow < boxRow + 3; currentRow++) {
      for (
        var currentColumn = boxColumn;
        currentColumn < boxColumn + 3;
        currentColumn++
      ) {
        if ((currentRow != row || currentColumn != column) &&
            _grid[currentRow][currentColumn] == value) {
          return true;
        }
      }
    }
    return false;
  }

  void _remember() {
    _history.add(
      _Snapshot(
        grid: copyGrid(_grid),
        givens: copyGrid(_givens),
        solution: copyGrid(_solution),
        notes: _notes.map((items) => Set<int>.of(items)).toList(),
        customPuzzle: _customPuzzle,
      ),
    );
    if (_history.length > 80) _history.removeAt(0);
  }

  void _undo() {
    if (!_canPlay) return;
    if (_usedSolve && _beforeReveal != null) {
      final old = _beforeReveal!;
      setState(() {
        _grid = GameRecord.decodeGrid(old['grid']);
        _notes = GameRecord.decodeNotes(old['notes']);
        if (_info!.solver) {
          _customPuzzle = true;
          _givens = blankGrid();
          _solution = blankGrid();
        }
        _usedSolve = false;
        _beforeReveal = null;
        _completedAt = null;
        _message = t('Last move undone.', '已復原上一步。');
      });
    } else {
      if (_history.isEmpty) return;
      final snapshot = _history.removeLast();
      setState(() {
        _grid = copyGrid(snapshot.grid);
        _givens = copyGrid(snapshot.givens);
        _solution = copyGrid(snapshot.solution);
        _notes = snapshot.notes;
        _customPuzzle = snapshot.customPuzzle;
        _completedAt = null;
        _message = t('Last move undone.', '已復原上一步。');
      });
    }
    unawaited(_save());
  }

  void _enter(int digit) {
    if (!_canPlay || _isSolved) return;
    final row = _selected ~/ 9;
    final column = _selected % 9;
    if (_givens[row][column] != 0 || (_pencil && _grid[row][column] != 0)) {
      return;
    }
    _remember();
    setState(() {
      if (_pencil) {
        final marks = _notes[_selected];
        if (!marks.add(digit)) marks.remove(digit);
        return;
      }
      _grid[row][column] = digit;
      _notes[_selected].clear();
      if (_isSolved) {
        _completedAt = _now().millisecondsSinceEpoch;
        _armedDigit = null;
        _message = '${t.completed} · $_time';
      } else if (_customPuzzle) {
        _message = isValidGrid(_grid) ? t.blank : t.check;
      } else {
        _message = digit != _solution[row][column]
            ? t('Check this number.', '請檢查這個數字。')
            : null;
      }
    });
    unawaited(_save());
  }

  void _erase() {
    if (!_canPlay || _isSolved) return;
    final row = _selected ~/ 9;
    final column = _selected % 9;
    if (_givens[row][column] != 0) return;
    _remember();
    setState(() {
      _grid[row][column] = 0;
      _notes[_selected].clear();
      _message = t('Cell cleared.', '已清除這一格。');
    });
    unawaited(_save());
  }

  Future<void> _solve() async {
    if (!_canPlay || _isSolved) return;
    final clues = copyGrid(_grid);
    if (_customPuzzle) {
      if (!clues.any((r) => r.any((n) => n != 0))) {
        setState(() => _message = t.blank);
        return;
      }
      if (!isValidGrid(clues)) {
        setState(() => _message = t.check);
        return;
      }
    }
    setState(() {
      _busy = true;
      _message = t('Checking your puzzle…', '正在檢查題目…');
    });
    try {
      SudokuGrid? answer;
      if (_customPuzzle) {
        final count = await compute(countSolutionsForIsolate, clues);
        if (!mounted) return;
        if (count != 1) {
          setState(() => _message = count == 0 ? t.noSolution : t.multiple);
          return;
        }
        answer = await compute(solveSudokuForIsolate, clues);
        if (!mounted) return;
        if (answer == null) {
          setState(() => _message = t.noSolution);
          return;
        }
      }
      _beforeReveal = {
        'grid': clues,
        'notes': [for (final n in _notes) n.toList()],
      };
      setState(() {
        if (answer != null) {
          _solution = answer;
          _givens = copyGrid(clues);
          _customPuzzle = false;
        }
        _pencil = false;
        _armedDigit = null;
        _usedSolve = true;
        _notes = emptyNotes();
        _message = t('Revealing the solution…', '正在顯示解答…');
      });
      final animate = !MediaQuery.disableAnimationsOf(context);
      for (var i = 0; i < 81; i++) {
        if (!mounted) return;
        final r = i ~/ 9, c = i % 9;
        if (_givens[r][c] != 0) continue;
        setState(() => _grid[r][c] = _solution[r][c]);
        if (animate) {
          await Future<void>.delayed(const Duration(milliseconds: 12));
        }
      }
      if (!mounted) return;
      setState(() => _message = t.solved);
      await _save();
    } on Object {
      if (mounted) setState(() => _message = t.noSolution);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _hint() {
    if (!_canPlay || _customPuzzle || _isSolved) return;
    bool needsHelp(int i) => _grid[i ~/ 9][i % 9] != _solution[i ~/ 9][i % 9];
    if (!needsHelp(_selected)) {
      _selected = List.generate(81, (i) => i).firstWhere(needsHelp);
    }
    _pencil = false;
    _hintsUsed++;
    _enter(_solution[_selected ~/ 9][_selected % 9]);
    if (!_isSolved) setState(() => _message = t('Hint placed.', '已填入提示。'));
  }

  void _togglePencil() {
    if (!_canPlay || _isSolved) return;
    setState(() => _pencil = !_pencil);
    unawaited(_save());
  }

  void _toggleFavorite() {
    if (!_canPlay) return;
    setState(() => _favorite = !_favorite);
    unawaited(_save());
  }

  void _onKey(KeyEvent event) {
    if (!_canPlay || event is! KeyDownEvent || !_focusNode.hasFocus) return;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      _move(-1, 0);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _move(1, 0);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _move(0, -1);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _move(0, 1);
    } else if (key == LogicalKeyboardKey.keyS) {
      unawaited(_solve());
    } else if (key == LogicalKeyboardKey.keyN) {
      _togglePencil();
    } else if (key == LogicalKeyboardKey.keyZ &&
        HardwareKeyboard.instance.isControlPressed) {
      _undo();
    } else if (key == LogicalKeyboardKey.escape) {
      setState(() => _armedDigit = null);
    } else if (key == LogicalKeyboardKey.backspace ||
        key == LogicalKeyboardKey.delete ||
        key == LogicalKeyboardKey.digit0) {
      _erase();
    } else {
      for (var digit = 1; digit <= 9; digit++) {
        if (key.keyId == 0x30 + digit ||
            key.keyId == 0x100000000 + 0x300 + digit) {
          _enter(digit);
          break;
        }
      }
    }
  }

  void _move(int dx, int dy) {
    final row = (_selected ~/ 9 + dy).clamp(0, 8).toInt();
    final column = (_selected % 9 + dx).clamp(0, 8).toInt();
    setState(() => _selected = row * 9 + column);
  }

  String get _time => elapsedLabel(_seconds);

  ThemeData get _theme {
    final palette = _palette;
    final brightness = palette.isLight ? Brightness.light : Brightness.dark;
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: palette.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.accent,
        brightness: brightness,
        surface: palette.panel,
        primary: palette.accent,
        onPrimary: palette.accentInk,
      ),
      useMaterial3: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = _palette;
    final content = _startupFailed
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(t.loadError, textAlign: TextAlign.center),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _startupFailed = false;
                      _loaded = false;
                    });
                    unawaited(_restore());
                  },
                  child: Text(t.tryAgain),
                ),
              ],
            ),
          )
        : !_loaded || _info == null
        ? const Center(child: CircularProgressIndicator())
        : KeyboardListener(
            focusNode: _focusNode,
            autofocus: true,
            onKeyEvent: _onKey,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final usable = (constraints.maxHeight - 314).clamp(
                  270.0,
                  580.0,
                );
                final width = (constraints.maxWidth - 28).clamp(0.0, usable);
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: SizedBox(
                      width: width,
                      child: Column(
                        children: [
                          _brandBar(),
                          _modes(),
                          const SizedBox(height: 7),
                          _gamePanel(compact: true),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
    return Theme(
      data: _theme,
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: AbsorbPointer(absorbing: _busy, child: content),
              ),
              if (_busy)
                Align(
                  alignment: Alignment.topCenter,
                  child: LinearProgressIndicator(
                    color: palette.accent,
                    minHeight: 2,
                  ),
                ),
              if (_saveFailed)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Material(
                    color: palette.errorBackground,
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              t.saveError,
                              style: TextStyle(color: palette.error),
                            ),
                          ),
                          TextButton(onPressed: _save, child: Text(t.tryAgain)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _brandBar() => Row(
    children: [
      Expanded(
        child: FittedBox(
          alignment: Alignment.centerLeft,
          fit: BoxFit.scaleDown,
          child: Text.rich(
            TextSpan(
              text: 'STILL ',
              style: TextStyle(
                fontFamily: 'serif',
                color: _palette.accent,
                fontSize: 16,
                letterSpacing: 3,
                fontWeight: FontWeight.bold,
              ),
              children: [
                TextSpan(
                  text: 'SUDOKU',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                    letterSpacing: 2,
                    color: _palette.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      IconButton(
        key: const Key('favorite'),
        onPressed: _toggleFavorite,
        icon: Icon(
          _favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: _favorite ? _palette.accent : _palette.text,
        ),
        tooltip: _favorite
            ? t('Remove favorite', '取消收藏')
            : t('Add favorite', '加入收藏'),
      ),
      IconButton(
        key: const Key('library'),
        onPressed: _library,
        icon: const Icon(Icons.collections_bookmark_outlined),
        tooltip: t.library,
      ),
      IconButton(
        key: const Key('settings'),
        onPressed: _showSettings,
        icon: const Icon(Icons.tune_rounded),
        tooltip: t.settings,
      ),
    ],
  );

  Widget _modes() => Container(
    decoration: BoxDecoration(
      color: _palette.panel,
      borderRadius: BorderRadius.circular(14),
    ),
    padding: const EdgeInsets.all(3),
    child: Row(
      children: [
        for (final item in [
          (GameKind.daily, Icons.calendar_month_outlined, _calendar),
          (
            GameKind.practice,
            Icons.grid_view_rounded,
            () => _resumeMode(false),
          ),
          (
            GameKind.manual,
            Icons.document_scanner_outlined,
            () => _resumeMode(true),
          ),
        ])
          Expanded(
            child: Builder(
              builder: (context) {
                final selected =
                    _info!.kind == item.$1 ||
                    (item.$1 == GameKind.manual && _info!.solver);
                final ink = selected ? _palette.accentInk : _palette.text;
                return Semantics(
                  selected: selected,
                  button: true,
                  child: InkWell(
                    key: ValueKey('mode-${item.$1.name}'),
                    onTap: item.$3,
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      decoration: BoxDecoration(
                        color: selected ? _palette.accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(item.$2, size: 16, color: ink),
                            const SizedBox(width: 5),
                            Text(
                              t.kind(item.$1),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: ink,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    ),
  );

  Widget _gamePanel({bool compact = false}) {
    final date = _info!.day;
    final name = _info!.solver ? t.kind(_info!.kind) : t.level(_difficulty);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                date == null
                    ? name
                    : '${date == _today ? t.today : date}  ·  $name',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _palette.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (_isSolved)
              Icon(
                statusIcon(
                  _usedSolve ? GameStatus.revealed : GameStatus.completed,
                ),
                color: _palette.accent,
                size: 17,
              ),
            const SizedBox(width: 8),
            Icon(Icons.schedule_rounded, size: 15, color: _palette.muted),
            const SizedBox(width: 6),
            Text(
              _time,
              key: const Key('clock'),
              style: TextStyle(
                color: _palette.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _board(),
        const SizedBox(height: 9),
        _numberPad(compact: true),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: _actionButton(
                Icons.edit_note_rounded,
                t.notes,
                _togglePencil,
                active: _pencil,
                enabled: !_isSolved,
                compact: true,
              ),
            ),
            if (!_info!.solver)
              Expanded(
                child: _actionButton(
                  Icons.lightbulb_outline_rounded,
                  t.hint,
                  _hint,
                  enabled: !_isSolved,
                  compact: true,
                ),
              ),
            Expanded(
              child: _actionButton(
                Icons.backspace_outlined,
                t.erase,
                _erase,
                enabled: !_isSolved,
                compact: true,
              ),
            ),
            Expanded(
              child: _actionButton(
                Icons.undo_rounded,
                t.undo,
                _undo,
                enabled: _history.isNotEmpty || _beforeReveal != null,
                compact: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('primary-mode-action'),
                onPressed: _info!.solver
                    ? _startCustomPuzzle
                    : date != null
                    ? _calendar
                    : _showDifficulty,
                icon: Icon(
                  _info!.solver
                      ? Icons.grid_on_rounded
                      : date != null
                      ? Icons.calendar_month
                      : Icons.refresh_rounded,
                  size: 18,
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _info!.solver
                        ? t('Blank board', '空白盤')
                        : date != null
                        ? t('Calendar', '挑戰日曆')
                        : t.newGame,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: FilledButton.icon(
                key: const Key('solve'),
                onPressed: _isSolved ? null : _solve,
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: Text(t.solve),
              ),
            ),
          ],
        ),
        if (_info!.solver)
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              key: const Key('scan'),
              onPressed: _scanPuzzle,
              icon: const Icon(Icons.document_scanner_rounded),
              label: Text(t.photo),
            ),
          ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Text(
            _message ??
                (_info!.solver
                    ? t.blank
                    : t('Choose a digit, then a square.', '先選數字，再點格子。')),
            key: ValueKey(_message),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _isSolved ? _palette.accent : _palette.muted,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _board() => MediaQuery.withNoTextScaling(
    child: AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _palette.panel,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: _palette.text.withValues(alpha: .08),
              blurRadius: 35,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 9,
            ),
            itemCount: 81,
            itemBuilder: (context, index) {
              final row = index ~/ 9;
              final col = index % 9;
              final value = _grid[row][col];
              final selected = index == _selected;
              final related =
                  row == _selected ~/ 9 ||
                  col == _selected % 9 ||
                  (row ~/ 3 == _selected ~/ 9 ~/ 3 &&
                      col ~/ 3 == _selected % 9 ~/ 3);
              final same =
                  value != 0 && value == _grid[_selected ~/ 9][_selected % 9];
              final conflict = _customPuzzle
                  ? _hasConflictAt(row, col)
                  : value != 0 && value != _solution[row][col];
              final thickRight = col == 2 || col == 5;
              final thickBottom = row == 2 || row == 5;
              return GestureDetector(
                key: ValueKey('cell-$index'),
                onTap: () {
                  setState(() => _selected = index);
                  if (_rapidEntry && _armedDigit != null) _enter(_armedDigit!);
                  _focusNode.requestFocus();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    color: selected
                        ? _palette.accent
                        : conflict
                        ? _palette.errorBackground
                        : same
                        ? _palette.same
                        : related
                        ? _palette.related
                        : _palette.panel,
                    border: Border(
                      left: BorderSide(
                        color: selected ? Colors.white : _palette.line,
                        width: selected
                            ? 3
                            : col % 3 == 0
                            ? 1.4
                            : .45,
                      ),
                      top: BorderSide(
                        color: selected ? Colors.white : _palette.line,
                        width: selected
                            ? 3
                            : row % 3 == 0
                            ? 1.4
                            : .45,
                      ),
                      right: BorderSide(
                        color: selected ? Colors.white : _palette.line,
                        width: selected
                            ? 3
                            : thickRight
                            ? 1.5
                            : .45,
                      ),
                      bottom: BorderSide(
                        color: selected ? Colors.white : _palette.line,
                        width: selected
                            ? 3
                            : thickBottom
                            ? 1.5
                            : .45,
                      ),
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: _palette.accent.withValues(alpha: .75),
                              blurRadius: 13,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: value != 0
                        ? AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            transitionBuilder: (child, animation) =>
                                ScaleTransition(scale: animation, child: child),
                            child: Text(
                              '$value',
                              key: ValueKey('$index-$value'),
                              style: TextStyle(
                                color: selected
                                    ? _palette.accentInk
                                    : conflict
                                    ? _palette.error
                                    : _customPuzzle || _givens[row][col] != 0
                                    ? _palette.given
                                    : _palette.entry,
                                fontFamily: 'serif',
                                fontSize: 22,
                                height: 1,
                                fontWeight: _givens[row][col] != 0
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                          )
                        : _noteView(index),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );

  Widget _noteView(int index) => _notes[index].isEmpty
      ? const SizedBox.expand()
      : GridView.count(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(1),
          crossAxisCount: 3,
          children: [
            for (var digit = 1; digit <= 9; digit++)
              Center(
                child: Text(
                  _notes[index].contains(digit) ? '$digit' : '',
                  style: TextStyle(color: _palette.entry, fontSize: 8),
                ),
              ),
          ],
        );

  Widget _numberPad({bool compact = false}) => Row(
    children: [
      for (var digit = 1; digit <= 9; digit++)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: InkWell(
              key: ValueKey('digit-$digit'),
              onTap: () {
                if (_rapidEntry) {
                  setState(
                    () => _armedDigit = _armedDigit == digit ? null : digit,
                  );
                } else {
                  _enter(digit);
                }
              },
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: compact ? 40 : 48,
                decoration: BoxDecoration(
                  color: _armedDigit == digit
                      ? _palette.accent
                      : _palette.panel,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _armedDigit == digit
                        ? _palette.accent
                        : _palette.line,
                  ),
                ),
                child: Center(
                  child: Text(
                    '$digit',
                    style: TextStyle(
                      color: _armedDigit == digit
                          ? _palette.accentInk
                          : _palette.text,
                      fontSize: compact ? 16 : 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );

  Widget _actionButton(
    IconData icon,
    String label,
    VoidCallback action, {
    bool active = false,
    bool enabled = true,
    bool compact = false,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: OutlinedButton(
      onPressed: enabled ? action : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: active ? _palette.accent : _palette.text,
        side: BorderSide(color: active ? _palette.accent : _palette.line),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 12,
          vertical: compact ? 5 : 10,
        ),
        backgroundColor: active ? _palette.related : null,
        textStyle: TextStyle(fontSize: compact ? 12 : 14),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: 4),
            Text(label),
          ],
        ),
      ),
    ),
  );

  Future<void> _showDifficulty() async {
    final choice = await _sheet<String>(
      SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                t('New practice puzzle', '開始自由練習'),
                style: TextStyle(color: _palette.text, fontSize: 22),
              ),
              const SizedBox(height: 8),
              for (final level in levels)
                ListTile(
                  key: ValueKey('choose-$level'),
                  title: Text(t.level(level)),
                  subtitle: Text(t.technique(level)),
                  trailing: _difficulty == level
                      ? Icon(Icons.check_circle, color: _palette.accent)
                      : null,
                  onTap: () => Navigator.pop(context, level),
                ),
            ],
          ),
        ),
      ),
    );
    if (mounted && choice != null) await _openGenerated(choice);
  }

  Future<void> _showSettings() async {
    if (!_canPlay) return;
    _modal = true;
    final originalZh = _zh;
    final original = _palette;
    final originalRapid = _rapidEntry;
    var rapid = _rapidEntry;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          backgroundColor: _palette.panel,
          title: Text(t.settings, style: TextStyle(color: _palette.text)),
          content: SizedBox(
            width: 520,
            height: MediaQuery.sizeOf(context).height * .55,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      t('Language', '語言'),
                      style: TextStyle(color: _palette.text),
                    ),
                    trailing: TextButton(
                      onPressed: () {
                        setState(() => _zh = !_zh);
                        refresh(() {});
                      },
                      child: Text(
                        _zh ? 'English' : '繁體中文',
                        style: TextStyle(color: _palette.accent),
                      ),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: _palette.accent,
                    title: Text(
                      t('Quick entry', '快速填數'),
                      style: TextStyle(color: _palette.text),
                    ),
                    subtitle: Text(
                      t(
                        'Tap a number, then fill cells with one tap.',
                        '先選數字，再連續點選格子。',
                      ),
                      style: TextStyle(color: _palette.muted),
                    ),
                    value: rapid,
                    onChanged: (value) {
                      rapid = value;
                      refresh(() {});
                      setState(() => _rapidEntry = value);
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t('COLOR PALETTES', '主題配色'),
                    style: TextStyle(
                      color: _palette.muted,
                      fontSize: 11,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: SudokuPalette.all.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: 115,
                          crossAxisSpacing: 9,
                          mainAxisSpacing: 9,
                        ),
                    itemBuilder: (context, index) {
                      final palette = SudokuPalette.all[index];
                      final chosen = _palette.id == palette.id;
                      return InkWell(
                        onTap: () => setState(() {
                          _palette = palette;
                          refresh(() {});
                        }),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: palette.panel,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: chosen ? palette.accent : palette.line,
                              width: chosen ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  for (final swatch in [
                                    palette.background,
                                    palette.accent,
                                    palette.given,
                                    palette.entry,
                                  ])
                                    Container(
                                      width: 12,
                                      height: 12,
                                      margin: const EdgeInsets.only(right: 3),
                                      decoration: BoxDecoration(
                                        color: swatch,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: palette.line),
                                      ),
                                    ),
                                ],
                              ),
                              const Spacer(),
                              Container(
                                height: 24,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.panelRaised,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    for (final value in ['1', '5', '9'])
                                      Text(
                                        value,
                                        style: TextStyle(
                                          color: palette.given,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                palette.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: palette.text,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _palette = original;
                  _rapidEntry = originalRapid;
                });
                Navigator.pop(dialogContext, false);
              },
              child: Text(t.cancel, style: TextStyle(color: _palette.accent)),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(t('Keep changes', '確認')),
            ),
          ],
        ),
      ),
    );
    _modal = false;
    if (!mounted) return;
    if (confirmed == true) {
      setState(() {
        _armedDigit = null;
        if (originalZh != _zh) {
          _message = _isSolved ? (_usedSolve ? t.solved : t.completed) : null;
        }
      });
      await _savePreferences();
    } else {
      setState(() {
        _zh = originalZh;
        _palette = original;
        _rapidEntry = originalRapid;
      });
    }
  }
}
