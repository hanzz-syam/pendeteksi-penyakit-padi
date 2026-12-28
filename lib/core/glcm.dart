/// GLCM yang mengikuti definisi skimage.feature.graycomatrix/graycoprops.
library;

import 'dart:math' as math;
import 'dart:typed_data';

const List<String> kGlcmProperties = [
  'contrast',
  'dissimilarity',
  'homogeneity',
  'energy',
  'correlation',
  'ASM',
];

/// Matriks GLCM (levels x levels) yang sudah dinormalisasi.
Float64List glcmMatrix(
  Uint8List gray,
  int width,
  int height, {
  required int distance,
  required int angleDegrees,
  required int levels,
  required bool symmetric,
}) {
  final rad = angleDegrees * math.pi / 180.0;
  final dr = (math.sin(rad) * distance).round();
  final dc = (math.cos(rad) * distance).round();
  final matrix = Float64List(levels * levels);

  for (var r = 0; r < height; r++) {
    final r2 = r + dr;
    if (r2 < 0 || r2 >= height) continue;
    for (var c = 0; c < width; c++) {
      final c2 = c + dc;
      if (c2 < 0 || c2 >= width) continue;
      final i = gray[r * width + c] * levels ~/ 256;
      final j = gray[r2 * width + c2] * levels ~/ 256;
      matrix[i * levels + j] += 1;
      if (symmetric) matrix[j * levels + i] += 1;
    }
  }

  var total = 0.0;
  for (final v in matrix) {
    total += v;
  }
  if (total > 0) {
    for (var k = 0; k < matrix.length; k++) {
      matrix[k] /= total;
    }
  }
  return matrix;
}

/// Menghitung keenam properti dari satu matriks.
Map<String, double> glcmProps(Float64List p, int levels) {
  var contrast = 0.0, dissimilarity = 0.0, homogeneity = 0.0, asm = 0.0;
  var meanI = 0.0, meanJ = 0.0;

  for (var i = 0; i < levels; i++) {
    for (var j = 0; j < levels; j++) {
      final v = p[i * levels + j];
      if (v == 0) continue;
      final d = i - j;
      contrast += v * d * d;
      dissimilarity += v * d.abs();
      homogeneity += v / (1 + d * d);
      asm += v * v;
      meanI += i * v;
      meanJ += j * v;
    }
  }

  var varI = 0.0, varJ = 0.0, cov = 0.0;
  for (var i = 0; i < levels; i++) {
    for (var j = 0; j < levels; j++) {
      final v = p[i * levels + j];
      if (v == 0) continue;
      final di = i - meanI, dj = j - meanJ;
      varI += v * di * di;
      varJ += v * dj * dj;
      cov += v * di * dj;
    }
  }
  final stdI = math.sqrt(varI), stdJ = math.sqrt(varJ);
  final correlation =
      (stdI < 1e-15 || stdJ < 1e-15) ? 1.0 : cov / (stdI * stdJ);

  return {
    'contrast': contrast,
    'dissimilarity': dissimilarity,
    'homogeneity': homogeneity,
    'energy': math.sqrt(asm),
    'correlation': correlation,
    'ASM': asm,
  };
}

class GlcmConfig {
  const GlcmConfig({
    this.imageSize = 128,
    this.distances = const [1],
    this.angles = const [0, 45, 90, 135],
    this.levels = 256,
    this.symmetric = true,
    this.properties = kGlcmProperties,
    this.meanOverAngles = false,
  });

  factory GlcmConfig.fromJson(Map<String, dynamic> json) => GlcmConfig(
        imageSize: json['image_size'] as int,
        distances: (json['distances'] as List).cast<int>(),
        angles: (json['angles'] as List).cast<int>(),
        levels: json['levels'] as int,
        symmetric: json['symmetric'] as bool,
        properties: (json['properties'] as List).cast<String>(),
        meanOverAngles: json['aggregation'] == 'mean',
      );

  final int imageSize;
  final List<int> distances;
  final List<int> angles;
  final int levels;
  final bool symmetric;
  final List<String> properties;

  /// false: vektor fitur = tiap properti x tiap jarak x tiap sudut.
  /// true : tiap properti dirata-rata menjadi satu angka.
  final bool meanOverAngles;
}

class GlcmFeatures {
  const GlcmFeatures(this.vector, this.summary);

  /// Urutan sama dengan skrip Colab.
  final List<double> vector;
  final Map<String, double> summary;
}

GlcmFeatures extractGlcmFeatures(Uint8List gray, GlcmConfig config) {
  final size = config.imageSize;
  final all = <Map<String, double>>[
    for (final d in config.distances)
      for (final a in config.angles)
        glcmProps(
          glcmMatrix(gray, size, size,
              distance: d,
              angleDegrees: a,
              levels: config.levels,
              symmetric: config.symmetric),
          config.levels,
        ),
  ];

  double mean(String name) =>
      all.map((m) => m[name]!).reduce((a, b) => a + b) / all.length;

  final vector = <double>[];
  for (final name in config.properties) {
    if (!kGlcmProperties.contains(name)) {
      throw FormatException('Properti GLCM tidak dikenal: $name');
    }
    if (config.meanOverAngles) {
      vector.add(mean(name));
    } else {
      vector.addAll(all.map((m) => m[name]!));
    }
  }
  return GlcmFeatures(
    vector,
    {for (final name in kGlcmProperties) name: mean(name)},
  );
}
