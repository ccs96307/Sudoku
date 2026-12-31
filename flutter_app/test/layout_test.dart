import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:still_sudoku/storage/game_record.dart';
import 'package:still_sudoku/storage/game_store.dart';
import 'package:still_sudoku/sudoku_app.dart';
import 'package:still_sudoku/sudoku_engine.dart';
import 'package:still_sudoku/theme_palette.dart';

/// Isolate screen geometry from platform channels; actual SQLite is tested in
/// game_store_test and the Android integration journey.
class _ScreenStore extends Fake implements GameStore {
  _ScreenStore({required this.zh});
  final bool zh;
  GameRecord record = GameRecord(
    info: GameInfo.custom(),
    grid: blankGrid(),
    givens: blankGrid(),
    solution: blankGrid(),
    notes: emptyNotes(),
    draft: true,
    updated: 0,
  );

  @override
  Future<String?> setting(String key) async =>
      key == 'preferences' ? jsonEncode({'zh': zh}) : '1';
  @override
  Future<GameRecord?> active() async => record;
  @override
  Future<void> save(GameRecord value) async => record = value;
  @override
  Future<void> putSetting(String key, String value) async {}
  @override
  Future<List<GameSummary>> month(String yearMonth, String level) async => [];
  @override
  Future<GameRecord?> lastMode({required bool solver}) async {
    final game = dailyPuzzle('2028-10-01', 'medium');
    return GameRecord(
      info: GameInfo.generated(game),
      grid: copyGrid(game.puzzle),
      givens: game.puzzle,
      solution: game.solution,
      notes: emptyNotes(),
      updated: 0,
    );
  }
}

void main() {
  for (final scale in [1.3, 2.0]) {
    testWidgets('larger system text remains usable at $scale', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(360, 740)
        ..padding = FakeViewPadding(top: 24, bottom: 30);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        MaterialApp(
          home: SudokuHome(
            store: _ScreenStore(zh: false),
            now: () => DateTime(2028, 12, 31),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('settings')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mode-daily')));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  }

  test('the active cell is readable in all twenty palettes', () {
    expect(SudokuPalette.all, hasLength(20));
    for (final theme in SudokuPalette.all) {
      final values = [
        theme.accent.computeLuminance(),
        theme.accentInk.computeLuminance(),
      ]..sort();
      expect(
        (values[1] + .05) / (values[0] + .05),
        greaterThan(4.5),
        reason: theme.name,
      );
      expect(theme.matchHighlight, isNot(theme.peerHighlight));
      expect(theme.peerHighlight, isNot(theme.panel));
    }
  });

  for (final size in [
    const Size(320, 568),
    const Size(360, 640),
    const Size(390, 844),
    const Size(800, 1280),
    const Size(393, 852),
    const Size(820, 1180),
  ]) {
    final ios = size.width == 393 || size.width == 820;
    for (final zh in [true, false]) {
      testWidgets(
        'board and controls are visible: $size / zh=$zh',
        (tester) async {
          final top = ios ? 59.0 : 24.0;
          final bottom = ios ? 34.0 : 48.0;
          tester.view
            ..devicePixelRatio = 1
            ..physicalSize = size
            ..padding = FakeViewPadding(top: top, bottom: bottom)
            ..viewPadding = FakeViewPadding(top: top, bottom: bottom);
          addTearDown(tester.view.reset);
          final db = _ScreenStore(zh: zh);
          await tester.pumpWidget(
            MaterialApp(
              home: SudokuHome(store: db, now: () => DateTime(2028, 12, 31)),
            ),
          );
          await tester.pumpAndSettle();
          Finder key(String name) => find.byKey(Key(name));
          void visible(String name) {
            expect(key(name), findsOneWidget);
            final rect = tester.getRect(key(name));
            expect(rect.top, greaterThanOrEqualTo(top), reason: name);
            expect(
              rect.bottom,
              lessThanOrEqualTo(size.height - bottom),
              reason: name,
            );
            expect(rect.left, greaterThanOrEqualTo(0), reason: name);
            expect(rect.right, lessThanOrEqualTo(size.width), reason: name);
          }

          for (final name in [
            'cell-0',
            'cell-80',
            'digit-9',
            'solve',
            'scan',
            'settings',
          ]) {
            visible(name);
          }
          Future<void> tap(String name) async {
            await tester.tap(key(name));
            await tester.pumpAndSettle();
          }

          await tap('cell-0');
          await tester.sendKeyEvent(LogicalKeyboardKey.numpad8);
          await tester.pumpAndSettle();
          expect(db.record.grid[0][0], 8);
          await tester.sendKeyEvent(LogicalKeyboardKey.numpad0);
          await tester.pumpAndSettle();
          expect(db.record.grid[0][0], 0);
          await tap('settings');
          await tester.ensureVisible(key('privacy'));
          await tap('privacy');
          expect(find.text('Still Sudoku  ·  1.0.0'), findsOneWidget);
          await tester.tap(find.text(zh ? '關閉' : 'Close'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(key('language'));
          await tap('language');
          await tester.tap(find.text(zh ? 'Cancel' : '取消'));
          await tester.pumpAndSettle();
          expect(find.text(zh ? '拍照辨識' : 'Scan photo'), findsOneWidget);
          await tap('mode-practice');
          for (final name in [
            'cell-0',
            'cell-80',
            'digit-9',
            'solve',
            'primary-mode-action',
          ]) {
            visible(name);
          }
          await tap('mode-daily');
          expect(key('day-2028-12-31'), findsOneWidget);
          await tester.pumpWidget(const SizedBox());
          await tester.pumpAndSettle();
        },
        variant: TargetPlatformVariant.only(
          ios ? TargetPlatform.iOS : TargetPlatform.android,
        ),
      );
    }
  }
}
