/// Operasi citra murni (tanpa Flutter) yang meniru OpenCV, supaya
/// preprocessing di HP sama dengan di Colab.
library;

import 'dart:typed_data';

/// Citra RGB 8-bit, urutan R,G,B per piksel.
class RgbImage {
  RgbImage(this.width, this.height, this.bytes)
      : assert(bytes.length == width * height * 3);

  final int width;
  final int height;
  final Uint8List bytes;
}

/// Setara cv2.resize(..., interpolation=cv2.INTER_LINEAR) untuk uint8.
RgbImage resizeBilinear(RgbImage src, int dw, int dh) {
  if (src.width == dw && src.height == dh) return src;
  final out = Uint8List(dw * dh * 3);
  final s = src.bytes;

  // OpenCV memakai rata-rata 2x2 bila diperkecil tepat setengah.
  if (src.width == dw * 2 && src.height == dh * 2) {
    final row = src.width * 3;
    for (var y = 0; y < dh; y++) {
      for (var x = 0; x < dw; x++) {
        final p = y * 2 * row + x * 6;
        for (var c = 0; c < 3; c++) {
          out[(y * dw + x) * 3 + c] =
              (s[p + c] + s[p + 3 + c] + s[p + row + c] + s[p + row + 3 + c] + 2) >>
                  2;
        }
      }
    }
    return RgbImage(dw, dh, out);
  }

  final x0 = Int32List(dw), x1 = Int32List(dw), ax = Int32List(dw);
  _axis(src.width, dw, x0, x1, ax);
  final y0 = Int32List(dh), y1 = Int32List(dh), ay = Int32List(dh);
  _axis(src.height, dh, y0, y1, ay);

  for (var y = 0; y < dh; y++) {
    final r0 = y0[y] * src.width * 3;
    final r1 = y1[y] * src.width * 3;
    final b1 = ay[y], b0 = 2048 - b1;
    for (var x = 0; x < dw; x++) {
      final a1 = ax[x], a0 = 2048 - a1;
      final p0 = x0[x] * 3, p1 = x1[x] * 3;
      for (var c = 0; c < 3; c++) {
        final top = s[r0 + p0 + c] * a0 + s[r0 + p1 + c] * a1;
        final bottom = s[r1 + p0 + c] * a0 + s[r1 + p1 + c] * a1;
        final v =
            (((b0 * (top >> 4)) >> 16) + ((b1 * (bottom >> 4)) >> 16) + 2) >> 2;
        out[(y * dw + x) * 3 + c] = v.clamp(0, 255);
      }
    }
  }
  return RgbImage(dw, dh, out);
}

/// Indeks tetangga dan bobot 11-bit untuk satu sumbu.
void _axis(int src, int dst, Int32List i0, Int32List i1, Int32List alpha) {
  final scale = src / dst;
  for (var d = 0; d < dst; d++) {
    var f = (d + 0.5) * scale - 0.5;
    var i = f.floor();
    f -= i;
    if (i < 0) {
      i = 0;
      f = 0;
    }
    if (i >= src - 1) {
      i = src - 1;
      f = 0;
    }
    i0[d] = i;
    i1[d] = i + 1 < src ? i + 1 : i;
    alpha[d] = (f * 2048).round();
  }
}

/// Setara cv2.cvtColor(..., cv2.COLOR_RGB2GRAY).
Uint8List toGray(RgbImage image) {
  final b = image.bytes;
  final gray = Uint8List(image.width * image.height);
  for (var i = 0, p = 0; i < gray.length; i++, p += 3) {
    gray[i] = (b[p] * 4899 + b[p + 1] * 9617 + b[p + 2] * 1868 + 8192) >> 14;
  }
  return gray;
}
