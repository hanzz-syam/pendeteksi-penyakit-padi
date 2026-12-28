import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'common.dart';

class PreviewCard extends StatelessWidget {
  const PreviewCard({
    super.key,
    required this.imageBytes,
    required this.busy,
    required this.analyzed,
    required this.onCamera,
    required this.onGallery,
  });

  final Uint8List? imageBytes;
  final bool busy;
  final bool analyzed;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: imageBytes == null
                    ? const _Placeholder()
                    : Stack(
                        key: ValueKey(identityHashCode(imageBytes)),
                        fit: StackFit.expand,
                        children: [
                          Image.memory(
                            imageBytes!,
                            fit: BoxFit.cover,
                            cacheWidth: 1080,
                            errorBuilder: (_, _, _) => const _Placeholder(),
                          ),
                          Positioned(
                            left: 12,
                            bottom: 12,
                            child: Pill(
                              busy
                                  ? 'Sedang dianalisis'
                                  : analyzed
                                      ? 'Analisis selesai'
                                      : 'Gambar siap dianalisis',
                              icon: busy
                                  ? Icons.hourglass_top_rounded
                                  : Icons.check_circle_rounded,
                              color: AppColors.deepForest,
                              background: Colors.white.withValues(alpha: 0.86),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: busy ? null : onCamera,
                  icon: const Icon(Icons.photo_camera_rounded),
                  label: const Text('Kamera'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: busy ? null : onGallery,
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('Galeri'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.background.withValues(alpha: 0.85),
            AppColors.softSage.withValues(alpha: 0.65),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1,
        ),
      ),
      child: const Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Color(0xE0FFFFFF),
                child: Icon(Icons.eco_rounded,
                    size: 32, color: AppColors.primaryGreen),
              ),
              SizedBox(height: 14),
              Text('Foto sehelai daun padi',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              SizedBox(height: 4),
              Text(
                'Cahaya cukup, fokus, dan daun memenuhi bingkai',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
