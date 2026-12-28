/// Status sumber model.
enum ModelStatus {
  /// Model asli dimuat dari assets.
  ready,

  /// File model belum ada: hasil hanya simulasi untuk menguji tampilan.
  demo,

  /// File ada tetapi gagal dimuat atau tidak cocok.
  error,
}

class Prediction {
  const Prediction({
    required this.label,
    required this.confidence,
    required this.scores,
    required this.preprocessMs,
    required this.inferenceMs,
    required this.status,
    this.confidenceIsProbability = true,
    this.glcmSummary = const {},
  });

  final String label;

  /// 0..1
  final double confidence;
  final Map<String, double> scores;
  final double preprocessMs;
  final double inferenceMs;
  final ModelStatus status;

  /// false bila SVM dilatih tanpa probability=True.
  final bool confidenceIsProbability;

  /// Rata-rata fitur tekstur dari semua sudut (khusus GLCM-SVM).
  final Map<String, double> glcmSummary;

  double get totalMs => preprocessMs + inferenceMs;
  bool get isDemo => status == ModelStatus.demo;
}

/// Hasil satu model: berhasil, atau pesan galat.
class ModelOutcome {
  const ModelOutcome.success(Prediction this.prediction) : error = null;
  const ModelOutcome.failure(String this.error) : prediction = null;

  final Prediction? prediction;
  final String? error;
}

double elapsedMs(Stopwatch watch) => watch.elapsedMicroseconds / 1000.0;
