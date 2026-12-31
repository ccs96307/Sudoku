// Rasterize the existing launcher mark without the alpha channel rejected by
// App Store Connect. Run from flutter_app: dart run tool/ios_icons.dart
import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;

void main() {
  const assets = 'ios/Runner/Assets.xcassets';
  final source = File('../tools/store_art.html').readAsStringSync();
  final path = RegExp(
    r"const markPath = new Path2D\('([^']+)'\)",
  ).firstMatch(source)?[1];
  if (path == null) throw StateError('Missing launcher path in store_art.html');
  // The original art uses a 108-unit canvas with translate(6, 3), scale(1.5).
  const scale = 24;
  const side = 108 * scale;
  final points = RegExp(r'[ML]([\d.]+),([\d.]+)').allMatches(path).map((m) {
    return img.Point(
      (6 + 1.5 * double.parse(m[1]!)) * scale,
      (3 + 1.5 * double.parse(m[2]!)) * scale,
    );
  }).toList();
  if (points.length != 16) throw StateError('Unexpected launcher geometry');
  final art = img.Image(width: side, height: side, numChannels: 3);
  final background = img.ColorRgb8(0x10, 0x19, 0x18);
  img.fill(art, color: background);
  img.fillPolygon(
    art,
    vertices: points,
    color: img.ColorRgb8(0xc4, 0xe7, 0xa2),
  );
  img.fillCircle(
    art,
    x: 54 * scale,
    y: 54 * scale,
    radius: 9 * scale,
    color: background,
  );
  for (final name in ['AppIcon.appiconset', 'LaunchImage.imageset']) {
    final folder = '$assets/$name';
    final manifest = jsonDecode(
      File('$folder/Contents.json').readAsStringSync(),
    );
    final files = <String>{};
    for (final entry in manifest['images'] as List) {
      final filename = entry['filename'] as String;
      if (!files.add(filename)) continue;
      final logical = double.parse(
        (entry['size'] as String? ?? '112').split('x').first,
      );
      final factor = int.parse((entry['scale'] as String).split('x').first);
      final size = (logical * factor).round();
      final icon = img.copyResize(
        art,
        width: size,
        height: size,
        interpolation: img.Interpolation.average,
      );
      File('$folder/$filename').writeAsBytesSync(img.encodePng(icon));
    }
  }
}
