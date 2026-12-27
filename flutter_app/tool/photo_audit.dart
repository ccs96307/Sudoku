import 'dart:convert';
import 'dart:io';

import 'package:still_sudoku/scan/decode.dart';
import 'package:still_sudoku/scan/classifier.dart';
import 'package:still_sudoku/scan/reader.dart';
import 'package:still_sudoku/scan/features.dart';
import 'package:still_sudoku/scan/geometry.dart';

void main(List<String> args) {
  final training = args.contains('--align-training');
  if (training && !args.first.endsWith('v2_train')) {
    throw ArgumentError('Orientation annotations are for training only.');
  }
  final model = training
      ? null
      : DigitModel(File('assets/digits.bin').readAsBytesSync());
  final paths =
      Directory(args.first)
          .listSync()
          .map((f) => f.path)
          .where((p) => p.endsWith('.jpg'))
          .toList()
        ..sort();
  for (final path in paths) {
    final name = path.split('/').last;
    final photo = decodeLuma(File(path).readAsBytesSync());
    final corners = locateBoard(photo);
    final labels = File(path.replaceFirst('.jpg', '.dat'))
        .readAsLinesSync()
        .skip(2)
        .join(' ')
        .trim()
        .split(RegExp(r'\s+'))
        .map(int.parse)
        .toList();
    if (labels.length != 81) throw StateError(name);
    if (!training) {
      final reading = corners == null
          ? null
          : readBoard(photo, corners, model!);
      stdout.writeln(
        jsonEncode({
          'file': name,
          'expected': labels.join(),
          'digits': reading != null && reading.plausible
              ? reading.digits.join()
              : null,
          'turns': reading?.turns,
          'uncertain': reading?.uncertain.toList(),
          'score': reading?.score,
          'conflicts': reading == null
              ? null
              : conflicts(reading.digits).toList(),
        }),
      );
      continue;
    }
    // Upright labels on seven rotated training scans.
    final quarterTurn = [
      'image1031.jpg',
      'image1036.jpg',
      'image1038.jpg',
      'image1039.jpg',
      'image1040.jpg',
      'image1043.jpg',
    ].contains(name);
    final turn = quarterTurn
        ? 1
        : name == 'image1083.jpg'
        ? 2
        : 0;
    final ordered = corners == null
        ? null
        : [for (var i = 0; i < 4; i++) corners[(i + turn) % 4]];
    final cells = ordered == null
        ? null
        : extractCells(Projection(ordered).warp(photo, boardSize));
    stdout.writeln(
      jsonEncode({
        'training': true,
        'file': name,
        'w': photo.width,
        'h': photo.height,
        'expected': labels.join(),
        'corners': corners?.expand((c) => [c.x, c.y]).toList(),
        'features': cells
            ?.map((x) => x == null ? null : base64Encode(x))
            .toList(),
      }),
    );
  }
}
