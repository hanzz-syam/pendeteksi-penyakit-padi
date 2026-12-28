import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

import 'config.dart';
import 'core/demo.dart';
import 'core/glcm.dart';
import 'core/image_ops.dart';
import 'core/svm.dart';
import 'models/prediction.dart';

class GlcmSvmService {
  ModelStatus status = ModelStatus.demo;
  String? loadError;
  GlcmConfig config = const GlcmConfig();
  SvmModel? _model;

  Future<void> load() async {
    final String text;
    try {
      text = await rootBundle.loadString(kSvmAsset);
    } catch (_) {
      status = ModelStatus.demo; // file belum ditempatkan
      return;
    }
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      config = GlcmConfig.fromJson(json['glcm'] as Map<String, dynamic>);
      _model = SvmModel.fromJson(json);
      status = ModelStatus.ready;
    } catch (e) {
      status = ModelStatus.error;
      loadError = 'svm_params.json gagal dibaca: $e';
    }
  }

  Future<ModelOutcome> predict(RgbImage image) async {
    if (status == ModelStatus.error) return ModelOutcome.failure(loadError!);
    try {
      return ModelOutcome.success(
          await _runInBackground(image, config, _model));
    } catch (e) {
      return ModelOutcome.failure('GLCM-SVM gagal: $e');
    }
  }

  // static agar closure isolate tidak ikut membawa objek service.
  static Future<Prediction> _runInBackground(
          RgbImage image, GlcmConfig config, SvmModel? model) =>
      kIsWeb
          ? Future.value(_run(image, config, model))
          : Isolate.run(() => _run(image, config, model));

  static Prediction _run(RgbImage image, GlcmConfig config, SvmModel? model) {
    final watch = Stopwatch()..start();
    final resized =
        resizeBilinear(image, config.imageSize, config.imageSize);
    final gray = toGray(resized);
    final preprocessMs = elapsedMs(watch);

    watch.reset();
    final features = extractGlcmFeatures(gray, config);

    if (model == null) {
      final scores = demoScores(resized);
      final label = topLabel(scores);
      return Prediction(
        label: label,
        confidence: scores[label]!,
        scores: scores,
        preprocessMs: preprocessMs,
        inferenceMs: elapsedMs(watch),
        status: ModelStatus.demo,
        glcmSummary: features.summary,
      );
    }

    final result = model.predict(features.vector);
    return Prediction(
      label: model.classes[result.index],
      confidence: result.scores[result.index],
      scores: Map.fromIterables(model.classes, result.scores),
      preprocessMs: preprocessMs,
      inferenceMs: elapsedMs(watch), // ekstraksi fitur + SVM
      status: ModelStatus.ready,
      confidenceIsProbability: result.isProbability,
      glcmSummary: features.summary,
    );
  }
}
