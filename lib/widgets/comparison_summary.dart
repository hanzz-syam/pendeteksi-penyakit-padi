import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/prediction.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class ComparisonSummary extends StatelessWidget {
  const ComparisonSummary({super.key, required this.glcm, required this.cnn});

  final Prediction glcm;
  final Prediction cnn;

  @override
  Widget build(BuildContext context) {
    final demo = glcm.isDemo || cnn.isDemo;
    final agree = glcm.label == cnn.label;
    final cnnFaster = cnn.totalMs < glcm.totalMs;
    final fast = math.min(glcm.totalMs, cnn.totalMs);
    final slow = math.max(glcm.totalMs, cnn.totalMs);
    final ratio = fast > 0 ? slow / fast : 1.0;
    final color = agree ? AppColors.emerald : AppColors.amber;
    final soft = agree ? AppColors.cnnSoft : AppColors.amberSoft;

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: soft,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.85)),
                ),
                child: Icon(
                  agree
                      ? Icons.handshake_rounded
                      : Icons.compare_arrows_rounded,
                  color: color,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(agree ? 'Kedua model sepakat' : 'Prediksi berbeda',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 17)),
                    Text(
                      agree
                          ? glcm.label
                          : '${glcm.label} vs ${cnn.label}',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _TimeBar('GLCM-SVM', glcm.totalMs, slow, AppColors.glcm,
              winner: !cnnFaster),
          const SizedBox(height: 10),
          _TimeBar('MobileNetV2', cnn.totalMs, slow, AppColors.cnn,
              winner: cnnFaster),
          const SizedBox(height: 14),
          Pill(
            '${cnnFaster ? 'MobileNetV2' : 'GLCM-SVM'} lebih cepat '
            '${ratio.toStringAsFixed(1)}×',
            icon: Icons.bolt_rounded,
          ),
          const SizedBox(height: 10),
          Text(
            demo
                ? 'Ada model dalam mode demo: perbandingan ini tidak boleh '
                    'dipakai sebagai data penelitian.'
                : 'Sepakat belum tentu benar. Akurasi diukur pada data uji '
                    'berlabel (lihat tab Info & Evaluasi).',
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _TimeBar extends StatelessWidget {
  const _TimeBar(this.name, this.ms, this.max, this.color,
      {required this.winner});

  final String name;
  final double ms;
  final double max;
  final Color color;
  final bool winner;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(name, style: const TextStyle(fontSize: 13)),
            if (winner) ...[
              const SizedBox(width: 4),
              Icon(Icons.bolt_rounded, size: 16, color: color),
            ],
            const Spacer(),
            Text('${ms.toStringAsFixed(1)} ms',
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 5),
        LinearProgressIndicator(
          value: max > 0 ? ms / max : 0,
          minHeight: 8,
          color: color,
          backgroundColor: AppColors.sage,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }
}
