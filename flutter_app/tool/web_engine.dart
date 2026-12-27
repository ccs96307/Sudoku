import 'dart:convert';
import 'dart:js_interop';

import 'package:still_sudoku/generator/generator.dart';

@JS('globalThis.stillPuzzle')
external set _install(JSFunction callback);

/// Only the generator is compiled. The original web UI and solver stay native.
void main() {
  _install = ((JSString key, JSString level) {
    final id = key.toDart;
    final difficulty = level.toDart;
    final result = id.startsWith('daily:')
        ? dailyPuzzle(id.split(':')[2], difficulty)
        : generateSeeded(id, difficulty);
    if (id != result.id) throw ArgumentError('Unsupported generator ID.');
    return jsonEncode(result.toJson()).toJS;
  }).toJS;
}
