import 'package:flutter/material.dart';

import 'scan/photo.dart';
import 'scan/reader.dart';
import 'sudoku_engine.dart';
import 'ui/labels.dart';

typedef Correction = ({SudokuGrid? grid, bool solve});

/// Choosing a brush and tapping writes directly, including over OCR mistakes.
class PuzzleScanReview extends StatefulWidget {
  const PuzzleScanReview({required this.scan, required this.labels, super.key});

  final ScanResult scan;
  final Labels labels;

  @override
  State<PuzzleScanReview> createState() => _PuzzleScanReviewState();
}

class _PuzzleScanReviewState extends State<PuzzleScanReview> {
  late final _digits = List.of(widget.scan.digits);
  late final _uncertain = Set.of(widget.scan.uncertain);
  final _edits = <({int index, int previous, bool uncertain})>[];
  int _brush = 1;
  bool _showPhoto = false;

  void _write(int i) {
    setState(() {
      _edits.add((
        index: i,
        previous: _digits[i],
        uncertain: _uncertain.remove(i),
      ));
      _digits[i] = _brush;
    });
  }

  void _undo() {
    final old = _edits.removeLast();
    setState(() {
      _digits[old.index] = old.previous;
      if (old.uncertain) _uncertain.add(old.index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.labels;
    final colors = Theme.of(context).colorScheme;
    final bad = conflicts(_digits);
    final any = _digits.any((n) => n != 0);
    final check = {...bad, ..._uncertain}.length;
    final caption = check > 0
        ? t(
            'Check $check marked ${check == 1 ? 'cell' : 'cells'} against the photo.',
            '請對照原圖，檢查標記的 $check 格。',
          )
        : t('Compare the clues with the photo.', '請對照原圖確認所有題目數字。');
    return Scaffold(
      appBar: AppBar(
        title: Text(t('Check clues', '校正題目')),
        actions: [
          IconButton(
            key: const Key('recrop'),
            tooltip: t('Crop or rotate', '重新裁切或旋轉'),
            onPressed: () =>
                Navigator.pop<Correction>(context, (grid: null, solve: false)),
            icon: const Icon(Icons.crop_rotate_rounded),
          ),
          IconButton(
            tooltip: t.undo,
            onPressed: _edits.isEmpty ? null : _undo,
            icon: const Icon(Icons.undo_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = (constraints.maxHeight - 260).clamp(252.0, 540.0);
            final size = (constraints.maxWidth - 28).clamp(0.0, maxWidth);
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: SizedBox(
                  width: size,
                  child: Column(
                    children: [
                      Text(
                        caption,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: bad.isNotEmpty
                              ? colors.error
                              : colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 10),
                      AspectRatio(
                        aspectRatio: 1,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (_showPhoto)
                              Image.memory(
                                widget.scan.preview,
                                fit: BoxFit.fill,
                              ),
                            if (!_showPhoto)
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: colors.onSurface,
                                    width: 1.5,
                                  ),
                                ),
                                child: GridView.builder(
                                  padding: EdgeInsets.zero,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 9,
                                      ),
                                  itemCount: 81,
                                  itemBuilder: (context, i) =>
                                      _cell(i, bad, colors, size / 16),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: TextButton.icon(
                              key: const Key('compare-photo'),
                              onPressed: () =>
                                  setState(() => _showPhoto = !_showPhoto),
                              icon: Icon(
                                _showPhoto
                                    ? Icons.edit_rounded
                                    : Icons.photo_outlined,
                              ),
                              label: Text(
                                _showPhoto
                                    ? t('Edit clues', '繼續校正')
                                    : t('View photo', '對照原圖'),
                              ),
                            ),
                          ),
                          TextButton.icon(
                            key: const Key('brush-0'),
                            icon: Icon(
                              _brush == 0
                                  ? Icons.check
                                  : Icons.backspace_outlined,
                            ),
                            label: Text(t.erase),
                            onPressed: () => setState(() {
                              _brush = 0;
                              _showPhoto = false;
                            }),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          for (var i = 1; i <= 9; i++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 1.5,
                                ),
                                child: Material(
                                  color: _brush == i
                                      ? colors.primary
                                      : colors.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(9),
                                  child: InkWell(
                                    key: Key('brush-$i'),
                                    borderRadius: BorderRadius.circular(9),
                                    onTap: () => setState(() {
                                      _brush = i;
                                      _showPhoto = false;
                                    }),
                                    child: SizedBox(
                                      height: 44,
                                      child: Center(
                                        child: Text(
                                          '$i',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: _brush == i
                                                ? colors.onPrimary
                                                : colors.onSurface,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t(
                          'Choose a number or Erase, then tap a cell.',
                          '選擇數字或清除，再點格子即可修改。',
                        ),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              key: const Key('import-scan'),
                              onPressed: !any
                                  ? null
                                  : () => Navigator.pop<Correction>(context, (
                                      grid: rows(_digits),
                                      solve: false,
                                    )),
                              child: Text(t('Use clues', '載入題目')),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton.icon(
                              key: const Key('solve-scan'),
                              onPressed: !any || bad.isNotEmpty
                                  ? null
                                  : () => Navigator.pop<Correction>(context, (
                                      grid: rows(_digits),
                                      solve: true,
                                    )),
                              icon: const Icon(
                                Icons.auto_awesome_rounded,
                                size: 18,
                              ),
                              label: Text(t.solve),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _cell(int i, Set<int> bad, ColorScheme colors, double fontSize) {
    final value = _digits[i];
    final error = bad.contains(i), unsure = _uncertain.contains(i);
    final row = i ~/ 9, col = i % 9;
    BorderSide line(int pos) => BorderSide(
      color: (pos + 1) % 3 == 0 ? colors.onSurface : colors.outlineVariant,
      width: (pos + 1) % 3 == 0 ? 1.4 : .65,
    );
    final t = widget.labels;
    return Semantics(
      label: t(
        'Row ${row + 1}, column ${col + 1}',
        '第 ${row + 1} 行，第 ${col + 1} 列',
      ),
      hint: error || unsure ? t.check : null,
      child: InkWell(
        key: Key('review-$i'),
        onTap: () => _write(i),
        child: Ink(
          decoration: BoxDecoration(
            color: error
                ? colors.errorContainer
                : unsure
                ? const Color(0xffffd78b)
                : colors.surface,
            border: Border(right: line(col), bottom: line(row)),
          ),
          child: Center(
            child: Text(
              value == 0 ? (unsure ? '?' : '') : '$value',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: error
                    ? colors.onErrorContainer
                    : unsure
                    ? const Color(0xff422404)
                    : colors.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
