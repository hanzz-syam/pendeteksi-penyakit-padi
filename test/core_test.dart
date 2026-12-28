import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:klasifikasi_padi/core/glcm.dart';

void main() {
  test('citra polos: contrast 0, energy 1', () {
    const config = GlcmConfig(imageSize: 8);
    final f = extractGlcmFeatures(Uint8List(64), config);
    expect(f.vector.length, 24);
    expect(f.summary['contrast'], 0);
    expect(f.summary['energy'], closeTo(1, 1e-12));
    expect(f.summary['correlation'], 1);
  });
}
