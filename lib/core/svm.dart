/// Inferensi SVC scikit-learn (konvensi LIBSVM, one-vs-one) + StandardScaler.
library;

import 'dart:math' as math;

class SvmResult {
  const SvmResult(this.index, this.scores, this.isProbability);

  /// Indeks kelas hasil voting, sama dengan SVC.predict().
  final int index;
  final List<double> scores;
  final bool isProbability;
}

class SvmModel {
  SvmModel._({
    required this.classes,
    required this.mean,
    required this.scale,
    required this.kernel,
    required this.gamma,
    required this.coef0,
    required this.degree,
    required this.supportVectors,
    required this.nSupport,
    required this.dualCoef,
    required this.intercept,
    required this.probA,
    required this.probB,
  });

  factory SvmModel.fromJson(Map<String, dynamic> json) {
    List<double> vec(Object? v) =>
        (v as List? ?? const []).map((e) => (e as num).toDouble()).toList();
    List<List<double>> mat(Object? v) => (v as List).map(vec).toList();

    final scaler = json['scaler'] as Map<String, dynamic>;
    final svm = json['svm'] as Map<String, dynamic>;
    final model = SvmModel._(
      classes: (json['classes'] as List).cast<String>(),
      mean: vec(scaler['mean']),
      scale: vec(scaler['scale']),
      kernel: svm['kernel'] as String,
      gamma: (svm['gamma'] as num).toDouble(),
      coef0: (svm['coef0'] as num).toDouble(),
      degree: (svm['degree'] as num).toInt(),
      supportVectors: mat(svm['support_vectors']),
      nSupport: (svm['n_support'] as List).cast<int>(),
      dualCoef: mat(svm['dual_coef']),
      intercept: vec(svm['intercept']),
      probA: vec(svm['prob_a']),
      probB: vec(svm['prob_b']),
    );
    model._validate();
    return model;
  }

  final List<String> classes;
  final List<double> mean, scale;
  final String kernel;
  final double gamma, coef0;
  final int degree;
  final List<List<double>> supportVectors;
  final List<int> nSupport;
  final List<List<double>> dualCoef;
  final List<double> intercept, probA, probB;

  int get featureCount => mean.length;

  void _validate() {
    final n = classes.length;
    final ok = n >= 2 &&
        scale.length == mean.length &&
        nSupport.length == n &&
        dualCoef.length == n - 1 &&
        intercept.length == n * (n - 1) ~/ 2 &&
        supportVectors.length == nSupport.fold<int>(0, (a, b) => a + b) &&
        supportVectors.every((v) => v.length == mean.length) &&
        const ['linear', 'rbf', 'poly', 'sigmoid'].contains(kernel);
    if (!ok) throw const FormatException('Struktur svm_params.json tidak valid');
  }

  SvmResult predict(List<double> features) {
    if (features.length != featureCount) {
      throw FormatException('Jumlah fitur ${features.length} tidak cocok '
          'dengan model (${mean.length}). Samakan konfigurasi GLCM.');
    }
    final x = [
      for (var i = 0; i < features.length; i++)
        (features[i] - mean[i]) / (scale[i] == 0 ? 1 : scale[i]),
    ];
    final k = [for (final sv in supportVectors) _kernelValue(x, sv)];

    final n = classes.length;
    final start = List<int>.filled(n, 0);
    for (var i = 1; i < n; i++) {
      start[i] = start[i - 1] + nSupport[i - 1];
    }

    final votes = List<int>.filled(n, 0);
    final decisions = <double>[];
    final margin = List<double>.filled(n, 0);
    var pair = 0;
    for (var i = 0; i < n; i++) {
      for (var j = i + 1; j < n; j++) {
        var sum = intercept[pair];
        for (var s = start[i]; s < start[i] + nSupport[i]; s++) {
          sum += dualCoef[j - 1][s] * k[s];
        }
        for (var s = start[j]; s < start[j] + nSupport[j]; s++) {
          sum += dualCoef[i][s] * k[s];
        }
        decisions.add(sum);
        votes[sum > 0 ? i : j]++;
        margin[i] += sum;
        margin[j] -= sum;
        pair++;
      }
    }

    if (probA.length == decisions.length && probB.length == decisions.length) {
      final probs = _coupledProbabilities(decisions);
      var bestProb = 0;
      for (var i = 1; i < n; i++) {
        if (probs[i] > probs[bestProb]) bestProb = i;
      }
      return SvmResult(bestProb, probs, true);
    }

    var best = 0;
    for (var i = 1; i < n; i++) {
      if (votes[i] > votes[best] ||
          (votes[i] == votes[best] && margin[i] > margin[best])) {
        best = i;
      }
    }
    // Tanpa Platt scaling: softmax dari skor, BUKAN probabilitas terkalibrasi.
    final score = [
      for (var i = 0; i < n; i++)
        votes[i] + margin[i] / (3 * (margin[i].abs() + 1)),
    ];
    final top = score.reduce(math.max);
    final exp = [for (final v in score) math.exp(v - top)];
    final total = exp.reduce((a, b) => a + b);
    return SvmResult(best, [for (final v in exp) v / total], false);
  }

  double _kernelValue(List<double> a, List<double> b) {
    if (kernel == 'rbf') {
      var sum = 0.0;
      for (var i = 0; i < a.length; i++) {
        final d = a[i] - b[i];
        sum += d * d;
      }
      return math.exp(-gamma * sum);
    }
    var dot = 0.0;
    for (var i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
    }
    switch (kernel) {
      case 'poly':
        return math.pow(gamma * dot + coef0, degree).toDouble();
      case 'sigmoid':
        final v = gamma * dot + coef0;
        final e = math.exp(2 * v);
        return e.isInfinite ? 1.0 : (e - 1) / (e + 1);
      default:
        return dot;
    }
  }

  /// Pairwise coupling LIBSVM (Wu, Lin & Weng), setara predict_proba().
  List<double> _coupledProbabilities(List<double> decisions) {
    final n = classes.length;
    final r = List.generate(n, (_) => List<double>.filled(n, 0));
    var pair = 0;
    for (var i = 0; i < n; i++) {
      for (var j = i + 1; j < n; j++) {
        final f = decisions[pair] * probA[pair] + probB[pair];
        final p = f >= 0
            ? math.exp(-f) / (1 + math.exp(-f))
            : 1 / (1 + math.exp(f));
        r[i][j] = p.clamp(1e-7, 1 - 1e-7);
        r[j][i] = 1 - r[i][j];
        pair++;
      }
    }
    // LIBSVM tidak melakukan iterasi untuk kasus dua kelas.
    if (n == 2) return [r[0][1], r[1][0]];

    final q = List.generate(n, (_) => List<double>.filled(n, 0));
    final p = List<double>.filled(n, 1 / n);
    for (var t = 0; t < n; t++) {
      for (var j = 0; j < n; j++) {
        if (j == t) continue;
        q[t][t] += r[j][t] * r[j][t];
        q[t][j] = -r[j][t] * r[t][j];
      }
    }
    final eps = 0.005 / n;
    final qp = List<double>.filled(n, 0);
    for (var iter = 0; iter < math.max(100, n); iter++) {
      var pqp = 0.0;
      for (var t = 0; t < n; t++) {
        qp[t] = 0;
        for (var j = 0; j < n; j++) {
          qp[t] += q[t][j] * p[j];
        }
        pqp += p[t] * qp[t];
      }
      var maxError = 0.0;
      for (var t = 0; t < n; t++) {
        maxError = math.max(maxError, (qp[t] - pqp).abs());
      }
      if (maxError < eps) break;
      for (var t = 0; t < n; t++) {
        final diff = (-qp[t] + pqp) / q[t][t];
        p[t] += diff;
        pqp = (pqp + diff * (diff * q[t][t] + 2 * qp[t])) /
            (1 + diff) /
            (1 + diff);
        for (var j = 0; j < n; j++) {
          qp[j] = (qp[j] + diff * q[t][j]) / (1 + diff);
          p[j] /= 1 + diff;
        }
      }
    }
    return p;
  }
}
