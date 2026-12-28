import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import 'config.dart';
import 'core/demo.dart';
import 'core/image_ops.dart';
import 'models/prediction.dart';

class MobileNetService {
  ModelStatus status = ModelStatus.demo;
  String? loadError;
  Interpreter? _interpreter;

  Future<void> load() async {
    final Uint8List bytes;
    try {
      final data = await rootBundle.load(kModelAsset);
      // ignore: avoid_print
      print('[PadiScan] Aset model terbaca: ${data.lengthInBytes} byte');
      bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } catch (e) {
      // ignore: avoid_print
      print('[PadiScan] Aset model tidak terbaca: $e');
      status = ModelStatus.demo; // file belum ditempatkan
      return;
    }
    try {
      final interpreter = Interpreter.fromBuffer(
        bytes,
        options: InterpreterOptions()..threads = kTfliteThreads,
      );
      interpreter.allocateTensors();

      final input = interpreter.getInputTensor(0).shape;
      final output = interpreter.getOutputTensor(0).shape;
      if (input.length != 4 || input[3] != 3) {
        throw FormatException('Bentuk input $input, harus [1, H, W, 3]');
      }
      if (output.last != kClassNames.length) {
        throw FormatException('Model punya ${output.last} kelas, '
            'config.dart punya ${kClassNames.length}');
      }
      // Pemanasan agar waktu inferensi pertama tidak bias.
      interpreter.invoke();

      _interpreter = interpreter;
      status = ModelStatus.ready;
    } catch (e) {
      status = ModelStatus.error;
      loadError = 'Model TFLite gagal dimuat: $e';
    }
  }

  Future<ModelOutcome> predict(RgbImage image) async {
    if (status == ModelStatus.error) return ModelOutcome.failure(loadError!);
    try {
      final interpreter = _interpreter;
      return ModelOutcome.success(
        interpreter == null
            ? await _demo(image)
            : await _infer(interpreter, image),
      );
    } catch (e) {
      return ModelOutcome.failure('MobileNetV2 gagal: $e');
    }
  }

  Future<Prediction> _infer(Interpreter interpreter, RgbImage image) async {
    final inputTensor = interpreter.getInputTensor(0);
    final shape = inputTensor.shape; // [1, H, W, 3]
    final params = inputTensor.params;

    final watch = Stopwatch()..start();
    final input = await _prepare(image, shape[2], shape[1], inputTensor.type,
        params.scale, params.zeroPoint);
    final preprocessMs = elapsedMs(watch);

    inputTensor.data = input;
    final inferenceMs = await _invoke(interpreter.address);

    final probabilities = _readOutput(interpreter.getOutputTensor(0));
    final scores = Map.fromIterables(kClassNames, probabilities);
    final label = topLabel(scores);
    return Prediction(
      label: label,
      confidence: scores[label]!,
      scores: scores,
      preprocessMs: preprocessMs,
      inferenceMs: inferenceMs,
      status: ModelStatus.ready,
    );
  }

  static Future<Uint8List> _prepare(RgbImage image, int width, int height,
          TensorType type, double scale, int zeroPoint) =>
      Isolate.run(() {
        final pixels = resizeBilinear(image, width, height).bytes;
        final values = Float32List(pixels.length);
        for (var i = 0; i < pixels.length; i++) {
          values[i] = switch (kMobileNetNormalization) {
            PixelNormalization.minusOneToOne => pixels[i] / 127.5 - 1.0,
            PixelNormalization.zeroToOne => pixels[i] / 255.0,
            PixelNormalization.none => pixels[i].toDouble(),
          };
        }
        if (type == TensorType.float32) return values.buffer.asUint8List();

        // Model terkuantisasi penuh (uint8 / int8).
        if (type != TensorType.uint8 && type != TensorType.int8) {
          throw FormatException('Tipe input $type belum didukung');
        }
        final low = type == TensorType.int8 ? -128 : 0;
        final out = Uint8List(pixels.length);
        for (var i = 0; i < values.length; i++) {
          out[i] = (values[i] / scale + zeroPoint).round().clamp(low, low + 255);
        }
        return out;
      });

  /// Hanya invoke() yang diukur, dijalankan di luar thread UI.
  static Future<double> _invoke(int address) => Isolate.run(() {
        final interpreter = Interpreter.fromAddress(address, allocated: true);
        final watch = Stopwatch()..start();
        interpreter.invoke();
        return elapsedMs(watch);
      });

  List<double> _readOutput(Tensor tensor) {
    final bytes = Uint8List.fromList(tensor.data);
    List<double> values;
    if (tensor.type == TensorType.float32) {
      values = bytes.buffer.asFloat32List().toList();
    } else {
      final raw = tensor.type == TensorType.int8
          ? bytes.buffer.asInt8List().toList()
          : bytes.toList();
      final params = tensor.params;
      values = [for (final v in raw) (v - params.zeroPoint) * params.scale];
    }

    // Bila model mengeluarkan logits, ubah ke probabilitas.
    final sum = values.fold<double>(0, (a, b) => a + b);
    if (values.any((v) => v < 0) || (sum - 1).abs() > 0.05) {
      final top = values.reduce(math.max);
      final exp = [for (final v in values) math.exp(v - top)];
      final total = exp.reduce((a, b) => a + b);
      values = [for (final v in exp) v / total];
    }
    return values;
  }

  static Future<Prediction> _demo(RgbImage image) => Isolate.run(() {
        final watch = Stopwatch()..start();
        final resized = resizeBilinear(image, 224, 224);
        final preprocessMs = elapsedMs(watch);
        watch.reset();
        final scores = demoScores(resized);
        final label = topLabel(scores);
        return Prediction(
          label: label,
          confidence: scores[label]!,
          scores: scores,
          preprocessMs: preprocessMs,
          inferenceMs: elapsedMs(watch),
          status: ModelStatus.demo,
        );
      });

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
