import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:still_sudoku/puzzle_scanner.dart';
import 'package:still_sudoku/scan/classifier.dart';
import 'package:still_sudoku/scan/decode.dart';
import 'package:still_sudoku/scan/features.dart';
import 'package:still_sudoku/scan/geometry.dart';
import 'package:still_sudoku/scan/photo.dart';
import 'package:still_sudoku/scan/reader.dart';
import 'package:still_sudoku/ui/labels.dart';

void main() {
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

  testWidgets(
    'a wrong OCR clue can be replaced, compared, undone or erased before solve',
    (tester) async {
      final clues = List.filled(81, 0)
        ..[0] = 5
        ..[8] = 5;
      final photo = ScanResult(clues, {
        1,
      }, previewPng(Luma(128, 128, Uint8List(16384))));
      Correction? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () async {
                  result = await Navigator.of(context).push<Correction>(
                    MaterialPageRoute(
                      builder: (_) => PuzzleScanReview(
                        scan: photo,
                        labels: const Labels(true),
                      ),
                    ),
                  );
                },
                child: const Text('open'),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      Future<void> tap(String name) async {
        await tester.tap(find.byKey(Key(name)));
        await tester.pumpAndSettle();
      }

      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('solve-scan')))
            .onPressed,
        isNull,
      );
      await tap('compare-photo');
      expect(find.byType(Image), findsOneWidget);
      await tap('brush-6');
      await tap('review-0');
      await tap('brush-0');
      await tap('review-8');
      await tester.tap(find.byTooltip('復原'));
      await tester.pumpAndSettle();
      await tap('solve-scan');
      expect(result?.grid?.first.first, 6);
      expect(result?.grid?.first.last, 5);
      expect(result?.solve, isTrue);
      expect(clues[0], 5);
    },
  );
}
