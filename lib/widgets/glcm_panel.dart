import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'common.dart';

class GlcmPanel extends StatelessWidget {
  const GlcmPanel({super.key, required this.features});

  final Map<String, double> features;

  static const _info = {
    'contrast': ('Contrast', 'Beda intensitas'),
    'dissimilarity': ('Dissimilarity', 'Ketidakmiripan'),
    'homogeneity': ('Homogeneity', 'Keseragaman lokal'),
    'energy': ('Energy', 'Keteraturan'),
    'correlation': ('Correlation', 'Keterkaitan piksel'),
    'ASM': ('ASM', 'Momen sudut kedua'),
  };

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: LayoutBuilder(
        builder: (context, box) {
          final width = (box.maxWidth - 10) / 2;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final entry in _info.entries)
                Container(
                  width: width,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryBackground.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.glassBorder,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.value.$1,
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.glcm)),
                      const SizedBox(height: 4),
                      Text(
                        (features[entry.key] ?? 0).toStringAsFixed(4),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      Text(entry.value.$2,
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.muted)),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
