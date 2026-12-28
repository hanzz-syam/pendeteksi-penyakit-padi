import 'core/demo.dart';
import 'core/image_ops.dart';
import 'models/prediction.dart';

/// Fallback MobileNetService untuk Web: TFLite native (dart:ffi) tidak berjalan
/// di browser, sehingga inferensi dijalankan dalam mode demo.
class MobileNetService {
  ModelStatus status = ModelStatus.demo;
  String? loadError;

  Future<void> load() async {
    status = ModelStatus.demo;
  }

  Future<ModelOutcome> predict(RgbImage image) async {
    try {
      final watch = Stopwatch()..start();
      final resized = resizeBilinear(image, 224, 224);
      final preprocessMs = elapsedMs(watch);
      watch.reset();
      final scores = demoScores(resized);
      final label = topLabel(scores);
      return ModelOutcome.success(
        Prediction(
          label: label,
          confidence: scores[label]!,
          scores: scores,
          preprocessMs: preprocessMs,
          inferenceMs: elapsedMs(watch),
          status: ModelStatus.demo,
        ),
      );
    } catch (e) {
      return ModelOutcome.failure('MobileNetV2 gagal: $e');
    }
  }

  void dispose() {}
}
