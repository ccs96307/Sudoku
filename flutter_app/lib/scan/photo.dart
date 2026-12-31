import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'classifier.dart';
import 'decode.dart';
import 'geometry.dart';
import 'reader.dart';

class ScanResult {
  const ScanResult(this.digits, this.uncertain, this.preview);
  final List<int> digits;
  final Set<int> uncertain;
  final Uint8List preview;
}

typedef _Request = ({
  Uint8List bytes,
  Uint8List model,
  bool cropped,
  int width,
  int height,
});

/// The native pickers and cropper stage images in Android's private cache
/// or iOS's temporary directory. Resolve aliases before checking the boundary:
/// never delete an original from a gallery or a file provider.
Future<void> discardPickerCopies(Iterable<String> paths) async {
  if (!Platform.isAndroid && !Platform.isIOS) return;
  for (final path in paths) {
    try {
      final cache = await Directory.systemTemp.resolveSymbolicLinks();
      final local = await File(path).resolveSymbolicLinks();
      if (!local.startsWith('$cache/')) continue;
      final file = File(local);
      await file.delete();
      final parent = file.parent;
      if (Platform.isAndroid &&
          parent.parent.path == cache &&
          parent.path.split('/').last.length == 36) {
        // Non-recursive; leave other pending imports alone.
        await parent.delete();
      }
    } on FileSystemException {
      // Cache eviction and a failed cleanup are not puzzle save failures.
    }
  }
}

/// Keep smaller JPEGs byte-exact. Scaling via image_picker re-encodes even
/// photos below the requested bounds. Large frames use the platform's scaled
/// decoder before we pass RGBA pixels to the background isolate.
Future<Uint8List> readPhotoBytes(XFile file) async {
  if (await file.length() > 32 * 1024 * 1024) {
    throw const FormatException('Photo is too large.');
  }
  return file.readAsBytes();
}

Future<ScanResult?> recognizeSudoku(
  Uint8List bytes, {
  bool cropped = false,
}) async {
  final model = Uint8List.sublistView(
    await rootBundle.load('assets/digits.bin'),
  );
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  ui.ImageDescriptor? descriptor;
  ui.Codec? codec;
  ui.Image? image;
  try {
    descriptor = await ui.ImageDescriptor.encoded(buffer);
    final w = descriptor.width, h = descriptor.height;
    if (w < 90 || h < 90) throw const FormatException('Photo is too small.');
    if (w <= 1600 && h <= 1600 && bytes[0] == 255 && bytes[1] == 216) {
      return compute(_scan, (
        bytes: bytes,
        model: model,
        cropped: cropped,
        width: 0,
        height: 0,
      ));
    }
    codec = await descriptor.instantiateCodec(
      targetWidth: w >= h && w > 1600 ? 1600 : null,
      targetHeight: h > w && h > 1600 ? 1600 : null,
    );
    image = (await codec.getNextFrame()).image;
    final pixels = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (pixels == null) throw const FormatException('Invalid photo.');
    return compute(_scan, (
      bytes: Uint8List.sublistView(pixels),
      model: model,
      cropped: cropped,
      width: image.width,
      height: image.height,
    ));
  } finally {
    image?.dispose();
    codec?.dispose();
    descriptor?.dispose();
    buffer.dispose();
  }
}

ScanResult? _scan(_Request request) {
  final photo = request.width == 0
      ? decodeLuma(request.bytes)
      : Luma.fromRgba(request.width, request.height, request.bytes);
  final w = photo.width - 1.0, h = photo.height - 1.0;
  final corners = request.cropped
      ? [const Corner(0, 0), Corner(w, 0), Corner(w, h), Corner(0, h)]
      : locateBoard(photo);
  if (corners == null) return null;
  final result = readBoard(
    photo,
    corners,
    DigitModel(request.model),
    orientation: request.cropped ? 0 : null,
  );
  if (!request.cropped && !result.plausible) return null;
  return ScanResult(result.digits, result.uncertain, previewPng(result.board));
}
