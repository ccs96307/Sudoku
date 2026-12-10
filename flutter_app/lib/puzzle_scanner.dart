import 'package:flutter/material.dart';

import 'sudoku_engine.dart';
import 'scanner_ocr_stub.dart'
    if (dart.library.io) 'scanner_ocr_mobile.dart'
    as scanner;

/// Reads digits from an image cropped tightly around a Sudoku board.
///
/// The caller lets the user square-crop the board first. The native scanner
/// recognizes each cell separately. OCR is reviewed before use because fonts,
/// glare, and handwritten digits can be ambiguous.
Future<SudokuGrid> recognizeSudoku(String imagePath) =>
    scanner.recognizeSudoku(imagePath);

class PuzzleScanReview extends StatefulWidget {
  const PuzzleScanReview({required this.initialGrid, super.key});

  final SudokuGrid initialGrid;

  @override
  State<PuzzleScanReview> createState() => _PuzzleScanReviewState();
}

class _PuzzleScanReviewState extends State<PuzzleScanReview> {
  late SudokuGrid _grid;
  int _selected = 40;
  int _digit = 1;

  @override
  void initState() {
    super.initState();
    _grid = copyGrid(widget.initialGrid);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return AlertDialog(
      title: const Text('Review scanned clues'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Check the detected digits. Select a number, then tap a cell '
                'to correct it. Tap a filled cell to erase it.',
              ),
              const SizedBox(height: 16),
              AspectRatio(
                aspectRatio: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.outline, width: 2),
                  ),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 9,
                        ),
                    itemCount: 81,
                    itemBuilder: (context, index) {
                      final row = index ~/ 9;
                      final column = index % 9;
                      final value = _grid[row][column];
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selected = index;
                            _grid[row][column] = value == 0 ? _digit : 0;
                          });
                        },
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _selected == index
                                ? colors.primaryContainer
                                : null,
                            border: Border(
                              right: BorderSide(
                                color: colors.outlineVariant,
                                width: column == 2 || column == 5 ? 1.5 : 0.5,
                              ),
                              bottom: BorderSide(
                                color: colors.outlineVariant,
                                width: row == 2 || row == 5 ? 1.5 : 0.5,
                              ),
                            ),
                          ),
                          child: value == 0
                              ? null
                              : FittedBox(
                                  child: Text(
                                    '$value',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: colors.onSurface,
                                    ),
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                children: [
                  for (var number = 1; number <= 9; number++)
                    SizedBox(
                      width: 36,
                      child: ChoiceChip(
                        label: Text('$number'),
                        selected: _digit == number,
                        onSelected: (_) => setState(() => _digit = number),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                ],
              ),
              TextButton(
                onPressed: () => setState(() {
                  _grid[_selected ~/ 9][_selected % 9] = 0;
                }),
                child: const Text('Erase selected cell'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _grid.expand((row) => row).every((value) => value == 0)
              ? null
              : () => Navigator.pop(context, _grid),
          icon: const Icon(Icons.check_rounded),
          label: const Text('Use this puzzle'),
        ),
      ],
    );
  }
}
