import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'geometry.dart';

/// Shared JPEG decoder for bounded phone imports and the photo audit.
Luma decodeLuma(Uint8List bytes) {
  final decoder = img.findDecoderForData(bytes);
  final info = decoder?.startDecode(bytes);
  if (info == null ||
      info.width < 90 ||
      info.height < 90 ||
      info.width * info.height > 18000000) {
    throw const FormatException('Unsupported size or format');
  }
  final decoded = decoder!.decodeFrame(0);
  if (decoded == null) throw const FormatException('Invalid frame');
  var source = img.bakeOrientation(decoded);
  if (source.width > 1600 || source.height > 1600) {
    source = img.copyResize(
      source,
      width: source.width >= source.height ? 1600 : null,
      height: source.width < source.height ? 1600 : null,
      interpolation: img.Interpolation.average,
    );
  }
  final output = Uint8List(source.width * source.height);
  var i = 0;
  for (final pixel in source) {
    output[i++] =
        (pixel.rNormalized * 54 +
                pixel.gNormalized * 183 +
                pixel.bNormalized * 18)
            .round()
            .clamp(0, 255);
  }
  return Luma(source.width, source.height, output);
}

Uint8List previewPng(Luma luma) {
  final image = img.Image.fromBytes(
    width: luma.width,
    height: luma.height,
    numChannels: 1,
    bytes: luma.pixels.buffer,
  );
  return img.encodePng(image, level: 2);
}
