import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as image;

import 'sudoku_engine.dart';

Future<SudokuGrid> recognizeSudoku(String imagePath) async {
  final source = image.decodeImage(await File(imagePath).readAsBytes());
  if (source == null || source.width == 0 || source.height == 0) {
    throw const FormatException('Could not read the cropped image.');
  }

  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final temporaryDirectory = await Directory.systemTemp.createTemp(
    'still_sudoku_scan_',
  );
  try {
    final grid = List.generate(9, (_) => List.filled(9, 0));
    final cellWidth = source.width / 9;
    final cellHeight = source.height / 9;

    // OCR the clear center of each cell separately. This avoids mistaking
    // grid lines for text and prevents adjacent clues from being merged into
    // one OCR token.
    for (var row = 0; row < 9; row++) {
      for (var column = 0; column < 9; column++) {
        final left = (column * cellWidth + cellWidth * 0.16).round();
        final top = (row * cellHeight + cellHeight * 0.16).round();
        final width = (cellWidth * 0.68).round();
        final height = (cellHeight * 0.68).round();
        final cellImage = image.copyCrop(
          source,
          x: left,
          y: top,
          width: width,
          height: height,
        );
        final file = File('${temporaryDirectory.path}/$row-$column.jpg');
        await file.writeAsBytes(image.encodeJpg(cellImage, quality: 95));
        final recognized = await recognizer.processImage(
          InputImage.fromFilePath(file.path),
        );
        final candidates = [
          for (final block in recognized.blocks)
            for (final line in block.lines)
              for (final element in line.elements)
                if (RegExp(r'^[1-9]$').hasMatch(element.text.trim()))
                  int.parse(element.text.trim()),
        ];
        if (candidates.isNotEmpty) grid[row][column] = candidates.first;
        await file.delete();
      }
    }
    return grid;
  } finally {
    await recognizer.close();
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  }
}
