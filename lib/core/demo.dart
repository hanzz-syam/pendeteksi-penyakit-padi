/// Simulasi untuk mode demo. BUKAN model, hanya heuristik warna.
library;

import '../config.dart';
import 'image_ops.dart';

Map<String, double> demoScores(RgbImage image) {
  final b = image.bytes;
  var green = 0, yellow = 0, brown = 0;
  for (var p = 0; p < b.length; p += 3) {
    final r = b[p], g = b[p + 1], bl = b[p + 2];
    if (g > r * 1.05 && g > bl) {
      green++;
    } else if (r > 150 && g > 130 && bl < 120) {
      yellow++;
    } else if (r > g && g > bl) {
      brown++;
    }
  }
  final n = b.length / 3;
  final raw = <String, double>{
    for (final name in kClassNames) name: 0.05,
  };
  void add(String name, double v) {
    if (raw.containsKey(name)) raw[name] = raw[name]! + v;
  }

  add('Healthy', green / n);
  add('Bacterial Leaf Blight', yellow / n * 1.5);
  add('Brown Spot', brown / n * 1.5);
  add('Leaf Smut', (1 - (green + yellow + brown) / n) * 0.5);

  final total = raw.values.reduce((a, c) => a + c);
  return raw.map((k, v) => MapEntry(k, v / total));
}

String topLabel(Map<String, double> scores) =>
    scores.entries.reduce((a, b) => b.value > a.value ? b : a).key;
