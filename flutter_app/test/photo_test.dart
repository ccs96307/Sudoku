import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:still_sudoku/generator/generator.dart' show dailyPuzzle;
import 'package:still_sudoku/puzzle_scanner.dart';
import 'package:still_sudoku/storage/game_record.dart';
import 'package:still_sudoku/storage/game_store.dart';
import 'package:still_sudoku/sudoku_app.dart';
import 'package:still_sudoku/theme_palette.dart';
import 'package:still_sudoku/scan/classifier.dart';
import 'package:still_sudoku/scan/decode.dart';
import 'package:still_sudoku/scan/features.dart';
import 'package:still_sudoku/scan/geometry.dart';
import 'package:still_sudoku/scan/photo.dart';
import 'package:still_sudoku/scan/reader.dart';
import 'package:still_sudoku/ui/labels.dart';

import '../integration_test/printed_grid.dart';

void main() {
  testWidgets(
    'bundled model reads the 29 printed clues and leaves blanks empty',
    (tester) async {
      final game = dailyPuzzle('2026-12-28', 'hard');
      final scan = await tester.runAsync(
        () => recognizeSudoku(printedGrid(game.puzzle)),
      );
      expect(scan, isNotNull);
      expect(scan!.digits, game.puzzle.expand((row) => row).toList());
      expect(scan.digits.where((digit) => digit > 0), hasLength(29));
      expect(scan.uncertain, isEmpty);
    },
  );

  test('blank, unreadable images and a collapsed outline are rejected', () {
    final photo = Luma(
      140,
      120,
      Uint8List(140 * 120)..fillRange(0, 140 * 120, 195),
    );
    expect(locateBoard(photo), isNull);
    expect(() => decodeLuma(Uint8List(20)), throwsFormatException);
    expect(() => DigitModel(Uint8List(20)), throwsFormatException);
    expect(validCorners(List.filled(4, const Corner(1, 1))), isFalse);
  });

  test('localizes an offset grid and never treats its lines as clues', () {
    const w = 760, h = 670;
    final pixels = Uint8List(w * h)..fillRange(0, w * h, 240);
    for (var y = 0; y <= 540; y++) {
      for (var x = 0; x <= 540; x++) {
        if (x % 60 <= 2 || y % 60 <= 2 || y == 540 || x == 540) {
          pixels[(y + 64) * w + x + 105] = 5;
        }
      }
    }
    final image = Luma(w, h, pixels);
    final corners = locateBoard(image)!;
    expect(corners.first.distanceTo(const Corner(105, 64)), lessThan(4));
    final model = DigitModel(File('assets/digits.bin').readAsBytesSync());
    final reading = readBoard(image, corners, model);
    expect(reading.digits, everyElement(0));
    expect(reading.board.width, boardSize);
  });

  testWidgets('denied camera keeps draft and allows retry from Photos', (
    tester,
  ) async {
    final store = _Store();
    final draft = store.current.info.id;
    final scanner = _Scanner()..denyCamera = true;
    await tester.pumpWidget(
      MaterialApp(
        home: SudokuHome(store: store, scanner: scanner),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(String key) async {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    await tap('scan');
    await tap('take-photo');
    expect(find.textContaining('請在設定中允許相機'), findsOneWidget);
    expect(store.current.info.id, draft);
    await tap('scan');
    await tap('choose-photo');
    expect(store.current.info.kind, GameKind.scan);
    expect(store.current.draft, isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  for (final source in ImageSource.values) {
    testWidgets('auto-fill stays editable until Solve: ${source.name}', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 568)
        ..padding = FakeViewPadding(top: 24, bottom: 48);
      addTearDown(tester.view.reset);
      final store = _Store();
      final previous = store.current.info.id;
      final scanner = _Scanner();

      Future<void> launch() async {
        await tester.pumpWidget(
          MaterialApp(
            home: SudokuHome(store: store, scanner: scanner),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<void> tap(Key key) async {
        await tester.tap(find.byKey(key));
        await tester.pumpAndSettle();
      }

      final pick = Key(
        source == ImageSource.camera ? 'take-photo' : 'choose-photo',
      );
      await launch();
      await tap(const Key('scan'));
      final help = find.textContaining('會自動填入解題器');
      final helpText = tester.widget<RichText>(
        find.descendant(of: help, matching: find.byType(RichText)),
      );
      expect(helpText.text.style?.color, SudokuPalette.all.first.text);
      await tap(pick);
      expect(scanner.source, source);
      final id = store.current.info.id;
      expect(id, isNot(previous));
      expect(store.current.info.kind, GameKind.scan);
      expect(store.current.draft, isTrue);
      expect(store.current.grid[0], [5, 0, 0, 0, 0, 0, 0, 0, 5]);
      expect(store.current.grid[7][5], 4);
      expect(store.current.uncertain, {0, 1});
      expect(store.current.givens, blankGrid());
      expect(store.current.solution, blankGrid());
      expect(find.text('?'), findsOneWidget);
      expect(find.text('載入題目'), findsNothing);
      expect(find.byKey(const Key('cell-80')), findsOneWidget);
      expect(
        tester.getRect(find.byKey(const Key('solve'))).bottom,
        lessThanOrEqualTo(520),
      );
      await tap(const Key('solve'));
      expect(find.text('請校正標示的數字。'), findsOneWidget);
      expect(store.current.draft, isTrue);
      await tap(const Key('compare-photo'));
      expect(find.byKey(const Key('scan-image')), findsOneWidget);
      await tap(const Key('recrop'));
      expect(scanner.cropped, isTrue);
      expect(store.current.info.id, id);
      await tap(const Key('cell-0'));
      await tap(const Key('digit-6'));
      expect(store.current.grid.first.first, 6);
      expect(store.current.uncertain, {1});
      await tap(const ValueKey(Icons.undo_rounded));
      expect(store.current.uncertain, {0, 1});
      expect(store.current.grid.first.first, 5);
      await tap(const Key('digit-6'));
      await tap(const Key('cell-0'));
      await tap(const Key('cell-8'));
      expect(store.current.grid.first.first, 6);
      expect(store.current.grid.first.last, 5);
      await tap(const ValueKey(Icons.backspace_outlined));
      expect(store.current.grid.first.last, 0);
      expect(store.current.info.original.first.last, 5);
      scanner.cancel = true;
      await tap(const Key('scan'));
      await tap(pick);
      expect(store.current.info.id, id);
      expect(store.current.grid.first.last, 0);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await launch();
      expect(store.current.info.id, id);
      expect(find.byKey(const Key('compare-photo')), findsNothing);
      expect(store.current.draft, isTrue);
      expect(store.current.grid.first.first, 6);
      expect(store.current.grid.first.last, 0);
      expect(store.current.uncertain, {1});
      expect(find.text('?'), findsOneWidget);
      await tap(const Key('cell-1'));
      await tap(const ValueKey(Icons.backspace_outlined));
      expect(store.current.uncertain, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  }
}

class _Scanner extends Fake implements PuzzleScanner {
  ImageSource? source;
  bool cropped = false;
  bool cancel = false;
  bool denyCamera = false;

  @override
  Future<PhotoCapture?> pick(ImageSource choice) async {
    source = choice;
    if (denyCamera && choice == ImageSource.camera) {
      throw PlatformException(code: 'camera_access_denied');
    }
    if (cancel) return null;
    final clues = List.filled(81, 0)
      ..[0] = 5
      ..[8] = 5
      ..[68] = 4;
    final bytes = previewPng(Luma(128, 128, Uint8List(16384)));
    return (bytes: bytes, scan: ScanResult(clues, {0, 1}, bytes));
  }

  @override
  Future<ScanResult?> crop(
    Uint8List original,
    SudokuPalette palette,
    Labels t,
  ) async {
    cropped = true;
    return null;
  }
}

class _Store extends Fake implements GameStore {
  GameRecord current = GameRecord(
    info: GameInfo.custom(),
    grid: blankGrid(),
    givens: blankGrid(),
    solution: blankGrid(),
    notes: emptyNotes(),
    updated: 0,
    draft: true,
  );
  @override
  Future<String?> setting(String key) async =>
      key == 'preferences' ? jsonEncode({'zh': true}) : '1';
  @override
  Future<GameRecord?> active() async => current;
  @override
  Future<void> save(GameRecord value) async =>
      current = GameRecord.fromRow(value.toRow());
}
