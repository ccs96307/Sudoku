import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import 'scan/photo.dart';
import 'theme_palette.dart';
import 'ui/labels.dart';

/// Keep bytes only for the current draft, never in game state or in SQLite.
/// This also lets the picker copy be deleted immediately after recognition.
typedef PhotoCapture = ({Uint8List bytes, ScanResult? scan});

class PuzzleScanner {
  final _picker = ImagePicker();

  Future<PhotoCapture?> pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      requestFullMetadata: false,
    );
    return file == null ? null : _read(file);
  }

  Future<PhotoCapture?> recover() async {
    final lost = await _picker.retrieveLostData();
    if (lost.isEmpty) return null;
    if (lost.exception != null) throw lost.exception!;
    final files = lost.files;
    return files == null || files.isEmpty ? null : _read(files.first);
  }

  Future<PhotoCapture> _read(XFile file) async {
    try {
      final bytes = await readPhotoBytes(file);
      return (bytes: bytes, scan: await recognizeSudoku(bytes));
    } finally {
      await discardPickerCopies([file.path]);
    }
  }

  /// The native cropper requires a path. Give it a private, short-lived copy,
  /// never the original gallery file. Cancel keeps the current draft intact.
  Future<ScanResult?> crop(
    Uint8List original,
    SudokuPalette palette,
    Labels t,
  ) async {
    final title = t('Crop to all four edges of the grid', '將裁切框對齊棋盤四邊');
    final folder = await Directory.systemTemp.createTemp('still-crop-');
    final source = File('${folder.path}/source');
    try {
      await source.writeAsBytes(original);
      final crop = await ImageCropper().cropImage(
        sourcePath: source.path,
        maxHeight: 1600,
        maxWidth: 1600,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressFormat: ImageCompressFormat.png,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: title,
            toolbarColor: palette.panel,
            toolbarWidgetColor: palette.text,
            lockAspectRatio: true,
            initAspectRatio: CropAspectRatioPreset.square,
          ),
          IOSUiSettings(
            title: title,
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
          ),
        ],
      );
      if (crop == null) return null;
      try {
        final bytes = await readPhotoBytes(XFile(crop.path));
        return await recognizeSudoku(bytes, cropped: true);
      } finally {
        await discardPickerCopies([crop.path]);
      }
    } finally {
      try {
        if (await source.exists()) await source.delete();
        await folder.delete();
      } on FileSystemException {
        // An evicted cache is harmless.
      }
    }
  }
}

/// Read-only comparison. All corrections happen on the regular solver board.
Future<bool?> comparePhoto(
  BuildContext context,
  Uint8List preview,
  Labels t,
  ThemeData theme,
) => showDialog<bool>(
  context: context,
  builder: (context) => Theme(
    data: theme,
    child: Dialog(
      insetPadding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: InteractiveViewer(
                maxScale: 4,
                child: Image.memory(preview, key: const Key('scan-image')),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              alignment: WrapAlignment.center,
              children: [
                TextButton.icon(
                  key: const Key('recrop'),
                  icon: const Icon(Icons.crop_rotate_rounded, size: 18),
                  label: Text(t.crop),
                  onPressed: () => Navigator.pop(context, true),
                ),
                FilledButton(
                  key: const Key('edit-clues'),
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(t.edit),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  ),
);
