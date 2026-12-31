import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'storage/game_record.dart';
import 'storage/game_store.dart';
import 'ui/calendar_sheet.dart';
import 'ui/labels.dart';
import 'ui/library_sheet.dart';
import 'ui/privacy_dialog.dart';
import 'puzzle_scanner.dart';
import 'scan/reader.dart' show conflicts;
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
    required this.uncertain,
  });
  final SudokuGrid grid;
  final SudokuGrid givens;
  final SudokuGrid solution;
  final List<Set<int>> notes;
  final bool customPuzzle;
  final Set<int> uncertain;
}

class SudokuHome extends StatefulWidget {
  const SudokuHome({this.store, this.now, this.scanner, super.key});
  final PuzzleScanner? scanner;
  final GameStore? store;
  final DateTime Function()? now;

  @override
  State<SudokuHome> createState() => _SudokuHomeState();
}

class _SudokuHomeState extends State<SudokuHome> with WidgetsBindingObserver {
  static const _storageKey = 'still_sudoku_state_v1';
  final _focusNode = FocusNode();
  late final _scanner = widget.scanner ?? PuzzleScanner();
  PhotoCapture? _capture;
  Set<int> _uncertain = {};
  bool _pickedCell = false;
  bool get _photoDraft => _customPuzzle && _info?.kind == GameKind.scan;
  String get _photoGuide => t.photoGuide(
    {..._uncertain, ...conflicts(_grid.expand((r) => r).toList())}.length,
  );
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
  String get _entryGuide => _photoDraft
      ? _photoGuide
      : _info?.solver == true
      ? t.blank
      : _rapidEntry
      ? t('Choose a digit, then a square.', '先選數字，再點格子。')
      : t('Select a square, then a digit.', '先點格子，再選數字。');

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
        String? legacy;
        if (widget.store == null) {
          try {
            legacy = await SharedPreferencesAsync().getString(_storageKey);
          } on Object {
            // Unavailable preferences should not block opening SQLite.
            // Keep the old slot in place for manual recovery.
          }
        }
        await db.migrate(legacy);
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
      if (mounted) {
        setState(() => _loaded = true);
        unawaited(_recoverPicker());
      }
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
    uncertain: Set.of(_uncertain),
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
      _capture = null;
      _uncertain = Set.of(game.uncertain);
      _pickedCell = false;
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
          (_isSolved
              ? (_usedSolve ? t.solved : t.completed)
              : _photoDraft
              ? _photoGuide
              : game.seconds > 0 || game.hints > 0 || game.favorite
              ? t.saved
              : _entryGuide);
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

  GameRecord _custom([SudokuGrid? clues, Set<int> uncertain = const {}]) =>
      GameRecord(
        uncertain: Set.of(uncertain),
        info: GameInfo.custom(clues),
        grid: copyGrid(clues ?? blankGrid()),
        givens: blankGrid(),
        solution: blankGrid(),
        notes: emptyNotes(),
        draft: true,
        updated: _now().millisecondsSinceEpoch,
        selected: uncertain.isEmpty ? 0 : uncertain.first,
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
          // The bottom route inherits MaterialApp's default (light) body
          // text. Also supply the palette color for unstyled sheet labels.
          child: DefaultTextStyle.merge(
            style: TextStyle(color: _palette.text),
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
    final choice = await _sheet<ImageSource>(
      SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: Text(
                t(
                  'Include all four corners. Printed clues fill the solver automatically, on this device.',
                  '請拍入印刷棋盤的四角。辨識只在本機進行，數字會自動填入解題器。',
                ),
                textAlign: TextAlign.center,
              ),
            ),
            ListTile(
              key: const Key('take-photo'),
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(t.camera),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              key: const Key('choose-photo'),
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(t.gallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    await _readPhoto(() => _scanner.pick(choice));
  }

  Future<void> _recoverPicker() async {
    if (kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android ||
        widget.store != null) {
      return;
    }
    await _readPhoto(_scanner.recover, recovering: true);
  }

  Future<void> _comparePhoto() async {
    final photo = _capture;
    if (!_canPlay || photo == null || !_photoDraft) return;
    _modal = true;
    bool? recrop;
    try {
      recrop = await comparePhoto(context, photo.scan!.preview, t, _theme);
    } finally {
      unawaited(MemoryImage(photo.scan!.preview).evict());
      _modal = false;
    }
    if (mounted && recrop == true) {
      await _readPhoto(() async => photo, recrop: true);
    }
  }

  Future<bool> _offerCrop() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => Theme(
          data: _theme,
          child: AlertDialog(
            title: Text(t('Full grid not found', '未找到完整棋盤')),
            content: Text(
              t(
                'Include all four corners. Try another photo, or crop around the full grid.',
                '請將棋盤四角都拍入，或手動框出完整的棋盤。',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(t.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(t('Crop', '手動裁切')),
              ),
            ],
          ),
        ),
      ) ??
      false;

  /// OCR is input, not a request for the answer. Persist the recognized
  /// board as a separate editable draft before exposing the Solve action.
  Future<void> _readPhoto(
    Future<PhotoCapture?> Function() pick, {
    bool recrop = false,
    bool recovering = false,
  }) async {
    if (!_canPlay) return;
    final oldMessage = _message;
    setState(() {
      _busy = true;
      if (!recovering) {
        _message = t('Reading printed clues…', '正在辨識題目…');
      }
    });
    PhotoCapture? capture;
    String? failure;
    try {
      final photo = await pick();
      if (!mounted || photo == null) return;
      var scan = photo.scan;
      if (recrop || scan == null) {
        if (!recrop && !await _offerCrop()) return;
        if (!mounted) return;
        scan = await _scanner.crop(photo.bytes, _palette, t);
      }
      if (!mounted || scan == null) return;
      if (!scan.digits.any((n) => n > 0)) {
        failure = t('No digits found. Try another photo.', '沒有辨識到數字，請重新拍攝。');
        return;
      }
      capture = (bytes: photo.bytes, scan: scan);
    } on Object catch (error) {
      failure = switch (error) {
        PlatformException(code: 'camera_access_denied') => t(
          'Allow Camera in Settings or choose a photo.',
          '請在設定中允許相機，或從相簿選圖。',
        ),
        PlatformException(code: 'camera_access_restricted') => t(
          'Camera restricted. Choose a photo.',
          '相機受限制，請從相簿選圖。',
        ),
        PlatformException(code: 'photo_access_denied') => t(
          'Allow Photos in Settings or take a photo.',
          '請在設定中允許照片存取，或直接拍照。',
        ),
        PlatformException(code: 'photo_access_restricted') => t(
          'Photos restricted. Try the camera.',
          '相簿受限制，請改用相機。',
        ),
        _ => t(
          'Could not read the photo. Check camera access or try another image.',
          '讀取失敗，請檢查相機權限或改用其他照片。',
        ),
      };
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _message = failure ?? oldMessage;
        });
      }
    }
    if (!mounted || capture == null) return;
    final scan = capture.scan!;
    final scanned = _custom(rows(scan.digits), scan.uncertain);
    await _switchGame(() async => scanned);
    if (mounted && _info?.id == scanned.info.id) {
      setState(() => _capture = capture);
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
        uncertain: Set.of(_uncertain),
      ),
    );
    if (_history.length > 80) _history.removeAt(0);
  }

  void _undo() {
    if (!_canPlay) return;
    _pickedCell = false;
    if (_usedSolve && _beforeReveal != null) {
      final old = _beforeReveal!;
      setState(() {
        _grid = GameRecord.decodeGrid(old['grid']);
        _notes = GameRecord.decodeNotes(old['notes']);
        _pencil = old['pencil'] == true;
        _armedDigit = null;
        if (_info!.solver) {
          _customPuzzle = true;
          _givens = blankGrid();
          _solution = blankGrid();
        }
        _usedSolve = false;
        _beforeReveal = null;
        _completedAt = null;
        _message = _photoDraft
            ? _photoGuide
            : t('Last move undone.', '已復原上一步。');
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
        _uncertain = snapshot.uncertain;
        _completedAt = null;
        _message = _photoDraft
            ? _photoGuide
            : t('Last move undone.', '已復原上一步。');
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
      if (_photoDraft) {
        _uncertain.remove(_selected);
        _pickedCell = false;
        _armedDigit = null;
      }
      _grid[row][column] = digit;
      _notes[_selected].clear();
      if (_isSolved) {
        _completedAt = _now().millisecondsSinceEpoch;
        _armedDigit = null;
        _message = '${t.completed} · $_time';
      } else if (_customPuzzle) {
        _message = _photoDraft
            ? _photoGuide
            : isValidGrid(_grid)
            ? t.blank
            : t.check;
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
      _armedDigit = null;
      _uncertain.remove(_selected);
      _pickedCell = false;
      _grid[row][column] = 0;
      _notes[_selected].clear();
      _message = _photoDraft ? _photoGuide : t('Cell cleared.', '已清除這一格。');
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
          setState(
            () => _message = count < 0
                ? t('Check the clues or add more digits.', '請核對題目，或補上更多數字。')
                : count == 0
                ? t.noSolution
                : t.multiple,
          );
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
        'pencil': _pencil,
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
        _capture = null;
        _pickedCell = false;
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
    _armedDigit = null;
    _hintsUsed++;
    _enter(_solution[_selected ~/ 9][_selected % 9]);
    if (!_isSolved) setState(() => _message = t('Hint placed.', '已填入提示。'));
  }

  void _togglePencil() {
    if (!_canPlay || _isSolved || _info!.solver) return;
    setState(() {
      _armedDigit = null;
      _pencil = !_pencil;
    });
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
        key == LogicalKeyboardKey.digit0 ||
        key == LogicalKeyboardKey.numpad0) {
      _erase();
    } else {
      for (var digit = 1; digit <= 9; digit++) {
        if (key.keyId == LogicalKeyboardKey.digit0.keyId + digit ||
            key.keyId == LogicalKeyboardKey.numpad0.keyId + digit) {
          _enter(digit);
          break;
        }
      }
    }
  }

  void _move(int dx, int dy) {
    final row = (_selected ~/ 9 + dy).clamp(0, 8).toInt();
    final column = (_selected % 9 + dx).clamp(0, 8).toInt();
    setState(() {
      _selected = row * 9 + column;
      _pickedCell = _photoDraft;
    });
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
                final tight = constraints.maxHeight < 630;
                // Both modes use two action rows, even on a 16:9 phone.
                // Keep the entire keypad reachable without shrinking the
                // board indefinitely when the user increases text size.
                final usable = (constraints.maxHeight - (tight ? 279 : 323))
                    .clamp(252.0, 580.0);
                final width = (constraints.maxWidth - 28).clamp(0.0, usable);
                return Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(vertical: tight ? 2 : 6),
                    child: SizedBox(
                      width: width,
                      child: Column(
                        children: [
                          if (tight)
                            IconButtonTheme(
                              data: IconButtonThemeData(
                                style: IconButton.styleFrom(
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  minimumSize: const Size.square(40),
                                  padding: const EdgeInsets.all(6),
                                ),
                              ),
                              child: _brandBar(),
                            )
                          else
                            _brandBar(),
                          _modes(tight: tight),
                          SizedBox(height: tight ? 3 : 7),
                          _gamePanel(tight: tight),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: palette.isLight
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Theme(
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
                            TextButton(
                              onPressed: _save,
                              child: Text(t.tryAgain),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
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

  Widget _modes({required bool tight}) => Container(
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
                      height: tight ? 34 : 38,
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

  Widget _gamePanel({required bool tight}) {
    final date = _info!.kind == GameKind.daily ? _info!.day : null;
    final name = _info!.solver ? t.kind(_info!.kind) : t.level(_difficulty);
    final compare = _photoDraft && _capture != null;
    return Column(
      children: [
        Row(
          children: [
            if (compare)
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    height: tight ? 24 : 32,
                    child: TextButton.icon(
                      key: const Key('compare-photo'),
                      icon: const Icon(Icons.image_outlined, size: 17),
                      style: TextButton.styleFrom(
                        foregroundColor: _palette.accent,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                      ),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(t.viewPhoto),
                      ),
                      onPressed: _comparePhoto,
                    ),
                  ),
                ),
              )
            else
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
        SizedBox(height: tight ? 4 : 8),
        _board(),
        SizedBox(height: tight ? 5 : 9),
        _numberPad(tight: tight),
        SizedBox(height: tight ? 3 : 5),
        Row(
          children: [
            if (_info!.solver)
              Expanded(
                flex: 3,
                child: _actionButton(
                  Icons.document_scanner_rounded,
                  t.photo,
                  _scanPuzzle,
                  key: const Key('scan'),
                  active: true,
                  tight: tight,
                ),
              ),
            if (!_info!.solver)
              Expanded(
                child: _actionButton(
                  Icons.edit_note_rounded,
                  t.notes,
                  _togglePencil,
                  active: _pencil,
                  enabled: !_isSolved,
                  tight: tight,
                ),
              ),
            if (!_info!.solver)
              Expanded(
                child: _actionButton(
                  Icons.lightbulb_outline_rounded,
                  t.hint,
                  _hint,
                  enabled: !_isSolved,
                  tight: tight,
                ),
              ),
            Expanded(
              flex: _info!.solver ? 2 : 1,
              child: _actionButton(
                Icons.backspace_outlined,
                t.erase,
                _erase,
                enabled: !_isSolved,
                tight: tight,
              ),
            ),
            Expanded(
              flex: _info!.solver ? 2 : 1,
              child: _actionButton(
                Icons.undo_rounded,
                t.undo,
                _undo,
                enabled: _history.isNotEmpty || _beforeReveal != null,
                tight: tight,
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
                  tapTargetSize: tight
                      ? MaterialTapTargetSize.shrinkWrap
                      : null,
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
                style: FilledButton.styleFrom(
                  tapTargetSize: tight
                      ? MaterialTapTargetSize.shrinkWrap
                      : null,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                label: FittedBox(fit: BoxFit.scaleDown, child: Text(t.solve)),
              ),
            ),
          ],
        ),
        if (tight) const SizedBox(height: 4),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Text(
            _message ?? _entryGuide,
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
              final marked = _photoDraft && _uncertain.contains(index);
              final unsure = marked && !conflict;
              const reviewInk = Color(0xff422404);
              final edge = conflict
                  ? _palette.error
                  : unsure
                  ? reviewInk
                  : _palette.accentInk;
              final thickRight = col == 2 || col == 5;
              final thickBottom = row == 2 || row == 5;
              return Semantics(
                label: t(
                  'Row ${row + 1}, column ${col + 1}',
                  '第 ${row + 1} 行，第 ${col + 1} 列',
                ),
                selected: selected,
                button: true,
                hint: conflict || marked ? t.check : null,
                child: GestureDetector(
                  key: ValueKey('cell-$index'),
                  onTap: () {
                    if (!_canPlay) return;
                    setState(() {
                      _selected = index;
                      _pickedCell = _photoDraft;
                    });
                    if (_rapidEntry && _armedDigit != null) {
                      _enter(_armedDigit!);
                    }
                    _focusNode.requestFocus();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    curve: Curves.easeOut,
                    decoration: BoxDecoration(
                      color: conflict
                          ? _palette.errorBackground
                          : unsure
                          ? const Color(0xffffd78b)
                          : selected
                          ? _palette.accent
                          : same
                          ? _palette.matchHighlight
                          : related
                          ? _palette.peerHighlight
                          : _palette.panel,
                      border: Border(
                        left: BorderSide(
                          color: selected ? edge : _palette.line,
                          width: selected
                              ? 3
                              : col % 3 == 0
                              ? 1.4
                              : .45,
                        ),
                        top: BorderSide(
                          color: selected ? edge : _palette.line,
                          width: selected
                              ? 3
                              : row % 3 == 0
                              ? 1.4
                              : .45,
                        ),
                        right: BorderSide(
                          color: selected ? edge : _palette.line,
                          width: selected
                              ? 3
                              : thickRight
                              ? 1.5
                              : .45,
                        ),
                        bottom: BorderSide(
                          color: selected ? edge : _palette.line,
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
                                  ScaleTransition(
                                    scale: animation,
                                    child: child,
                                  ),
                              child: Text(
                                '$value',
                                key: ValueKey('$index-$value'),
                                style: TextStyle(
                                  color: conflict
                                      ? _palette.error
                                      : unsure
                                      ? reviewInk
                                      : selected
                                      ? _palette.accentInk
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
                          : marked
                          ? const Text(
                              '?',
                              style: TextStyle(
                                color: reviewInk,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            )
                          : _noteView(index),
                    ),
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
                  style: TextStyle(
                    color: index == _selected
                        ? _palette.accentInk
                        : _palette.entry,
                    fontSize: 9,
                    height: 1,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        );

  Widget _numberPad({required bool tight}) => Row(
    children: [
      for (var digit = 1; digit <= 9; digit++)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: InkWell(
              key: ValueKey('digit-$digit'),
              onTap: () {
                if (_isSolved || !_canPlay) return;
                // Photo edits are one-shot: accept cell-first as well as
                // number-first without arming an accidental second overwrite.
                if (_rapidEntry && !(_photoDraft && _pickedCell)) {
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
                height: tight ? 36 : 40,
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
                      fontSize: 16,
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
    Key? key,
    bool active = false,
    bool enabled = true,
    required bool tight,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: OutlinedButton(
      key: key ?? ValueKey(icon),
      onPressed: enabled ? action : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: active ? _palette.accent : _palette.text,
        side: BorderSide(color: active ? _palette.accent : _palette.line),
        tapTargetSize: tight ? MaterialTapTargetSize.shrinkWrap : null,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        backgroundColor: active ? _palette.related : null,
        textStyle: const TextStyle(fontSize: 12),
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
    await _save();
    if (!mounted || _saveFailed) {
      _modal = false;
      return;
    }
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
                    title: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        t('Language', '語言'),
                        style: TextStyle(color: _palette.text),
                      ),
                    ),
                    trailing: TextButton(
                      key: const Key('language'),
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
                  TextButton.icon(
                    key: const Key('privacy'),
                    icon: const Icon(Icons.privacy_tip_outlined, size: 17),
                    onPressed: () => showPrivacyDialog(context, t),
                    style: TextButton.styleFrom(
                      foregroundColor: _palette.accent,
                    ),
                    label: Text(t('Privacy policy', '隱私權政策')),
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
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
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
                                          border: Border.all(
                                            color: palette.line,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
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
                                      Flexible(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            value,
                                            style: TextStyle(
                                              color: value == '5'
                                                  ? palette.entry
                                                  : palette.given,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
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
                  const SizedBox(height: 16),
                  Text(
                    t(
                      'Offline OCR model trained on the Sudoku dataset by Baptiste Wicht and Jean Hennebert. '
                          'Adapted cells and weights, CC BY 4.0.\n',
                      '離線辨識模型以 Baptiste Wicht 與 Jean Hennebert 的 Sudoku 資料集訓練，'
                          '格子特徵及模型權重為改作，CC BY 4.0。\n',
                    ),
                    style: TextStyle(color: _palette.muted, fontSize: 12),
                  ),
                  SelectableText(
                    'https://github.com/wichtounet/sudoku_dataset\n'
                    'https://creativecommons.org/licenses/by/4.0/',
                    style: TextStyle(color: _palette.muted, fontSize: 12),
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
              key: const Key('keep-settings'),
              style: FilledButton.styleFrom(
                backgroundColor: _palette.accent,
                foregroundColor: _palette.accentInk,
              ),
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
        _pickedCell = false;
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
