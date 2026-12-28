import 'package:flutter/material.dart';

import '../config.dart';
import '../models/prediction.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class ResultCard extends StatelessWidget {
  const ResultCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.soft,
    required this.outcome,
  });

  final String name;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color soft;
  final ModelOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final p = outcome.prediction;
    return SoftCard(
      padding: const EdgeInsets.all(14),
      borderColor: AppColors.glassBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: soft,
              border: Border.all(color: Colors.white.withValues(alpha: 0.85)),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(height: 10),
          Text(name,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          Text(subtitle,
              style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          const SizedBox(height: 12),
          if (p == null)
            Text(outcome.error!,
                style: const TextStyle(color: Color(0xFFB3261E), fontSize: 12))
          else
            ..._result(p),
        ],
      ),
    );
  }

  List<Widget> _result(Prediction p) => [
        if (p.isDemo) ...[
          const Pill('SIMULASI',
              icon: Icons.science_rounded,
              color: AppColors.amber,
              background: AppColors.amberSoft),
          const SizedBox(height: 8),
        ],
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: soft, borderRadius: BorderRadius.circular(14)),
          child: Text(p.label,
              style: TextStyle(
                  color: accent, fontWeight: FontWeight.w800, height: 1.2)),
        ),
        const SizedBox(height: 14),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: p.confidence),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (_, value, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${(value * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w800)),
              Text(p.confidenceIsProbability ? 'Confidence' : 'Skor relatif',
                  style:
                      const TextStyle(color: AppColors.muted, fontSize: 12)),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: accent,
                backgroundColor: soft,
                borderRadius: BorderRadius.circular(8),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Pill('${p.totalMs.toStringAsFixed(1)} ms',
            icon: Icons.timer_outlined, color: accent, background: soft),
        const SizedBox(height: 6),
        Text(
          'Praproses ${p.preprocessMs.toStringAsFixed(1)} ms\n'
          'Inferensi ${p.inferenceMs.toStringAsFixed(1)} ms',
          style: const TextStyle(color: AppColors.muted, fontSize: 11),
        ),
        if (p.confidence < kLowConfidence) ...[
          const SizedBox(height: 8),
          const Text('Keyakinan rendah, coba foto ulang',
              style: TextStyle(color: AppColors.amber, fontSize: 12)),
        ],
      ];
}
