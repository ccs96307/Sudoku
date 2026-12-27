import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:still_sudoku/scan/classifier.dart';
import 'package:still_sudoku/scan/geometry.dart';
import 'package:still_sudoku/scan/reader.dart';

@JS('globalThis.stillScan')
external set _install(JSFunction callback);

/// Web Worker entry point. The browser decodes the file; the App and Web
/// share the rest of the geometry, segmentation, orientation and OCR code.
void main() {
  _install =
      ((
            JSUint8Array rgba,
            JSNumber width,
            JSNumber height,
            JSUint8Array weights,
            JSString manual,
          ) {
            final source = Luma.fromRgba(
              width.toDartInt,
              height.toDartInt,
              rgba.toDart,
            );
            final manualJson = manual.toDart;
            final specified = manualJson.isNotEmpty;
            final corners = specified
                ? [
                    for (final p in jsonDecode(manualJson) as List)
                      Corner(
                        (p[0] as num).toDouble(),
                        (p[1] as num).toDouble(),
                      ),
                  ]
                : locateBoard(source);
            if (corners == null || !validCorners(corners)) {
              return {'detected': false}.jsify();
            }
            final result = readBoard(
              source,
              corners,
              DigitModel(weights.toDart),
            );
            final outline = [
              for (final p in corners) [p.x, p.y],
            ];
            if (!specified && !result.plausible) {
              return {'detected': false, 'outline': outline}.jsify();
            }
            final preview = Uint8List.fromList(result.board.pixels).toJS;
            return {
              'detected': true,
              'outline': outline,
              'digits': result.digits,
              'uncertain': result.uncertain.toList(),
              'preview': preview,
              'size': result.board.width,
            }.jsify();
          })
          .toJS;
}
