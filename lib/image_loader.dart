import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image/image.dart' as img;

import 'core/image_ops.dart';

/// Decode foto (termasuk rotasi EXIF, seperti cv2.imread) di luar thread UI.
Future<RgbImage> loadRgbImage(Uint8List bytes) =>
    kIsWeb ? Future.value(_decode(bytes)) : Isolate.run(() => _decode(bytes));

RgbImage _decode(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw const FormatException(
        'Format gambar tidak didukung. Gunakan JPG atau PNG.');
  }
  final upright = img
      .bakeOrientation(decoded)
      .convert(format: img.Format.uint8, numChannels: 3);
  return RgbImage(
    upright.width,
    upright.height,
    upright.getBytes(order: img.ChannelOrder.rgb),
  );
}
