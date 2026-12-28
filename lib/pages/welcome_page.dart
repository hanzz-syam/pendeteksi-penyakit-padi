import 'package:flutter/material.dart';

import '../config.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/rice_logo.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({
    super.key,
    required this.appState,
    required this.onStartDetection,
    required this.onOpenMenu,
    required this.onOpenInfo,
    required this.onOpenSettings,
  });

  final AppState appState;
  final VoidCallback onStartDetection;
  final VoidCallback onOpenMenu;
  final VoidCallback onOpenInfo;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return LiquidBackground(
          child: Scaffold(
            body: Stack(
              children: [
                // Foto latar padi penuh layar dengan gradasi langit putih lembut
                // di atas agar logo & judul terbaca jelas tanpa kotak pembungkus.
                Positioned.fill(
                  child: IgnorePointer(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          kHeroBgAsset,
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                          cacheWidth: 1080,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.transparent,
                                const Color(0xFF0B5A32).withValues(alpha: 0.34),
                              ],
                              stops: const [0.0, 0.72, 1.0],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Gelombang hijau botani lembut di bagian bawah
                Positioned(
                  left: -40,
                  right: -40,
                  bottom: -20,
                  height: 185,
                  child: IgnorePointer(
                    child: CustomPaint(painter: _GlassWavePainter()),
                  ),
                ),
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: 460,
                              minHeight: constraints.maxHeight,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 18,
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // Hero bersih tanpa kotak pembungkus
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 12,
                                      bottom: 24,
                                    ),
                                    child: Column(
                                      children: [
                                        const RiceLogo(size: 108, framed: false),
                                        const SizedBox(height: 12),
                                        Text(
                                          appState.tr(
                                            'Klasifikasi',
                                            'Rice Leaf',
                                          ),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 30,
                                            height: 1.15,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.ink,
                                            shadows: [
                                              Shadow(
                                                color: Color(0xB3FFFFFF),
                                                blurRadius: 12,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          appState.tr(
                                            'Penyakit Daun Padi',
                                            'Disease Classification',
                                          ),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 28,
                                            height: 1.18,
                                            fontWeight: FontWeight.w800,
                                            color: Color.fromARGB(255, 19, 53, 31),
                                            shadows: [
                                              Shadow(
                                                color: Color(0xCCFFFFFF),
                                                blurRadius: 12,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          appState.tr(
                                            'Deteksi Dini, Selamatkan Panen',
                                            'Early Detection, Save the Harvest',
                                          ),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.ink,
                                            shadows: [
                                              Shadow(
                                                color: Color(0xCCFFFFFF),
                                                blurRadius: 10,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Tombol langsung mengambang di atas foto padi (tanpa kotak luar)
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GlassPrimaryButton(
                                        height: 56,
                                        onPressed: onStartDetection,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.photo_camera_rounded,
                                            ),
                                            const SizedBox(width: 10),
                                            Text(
                                              appState.tr(
                                                'Mulai Deteksi',
                                                'Start Detection',
                                              ),
                                              style: const TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            const Icon(
                                              Icons.chevron_right_rounded,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: GlassSecondaryButton(
                                              height: 48,
                                              onPressed: onOpenInfo,
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  const Icon(
                                                    Icons.menu_book_rounded,
                                                    size: 19,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(appState.tr(
                                                      'Informasi', 'Info')),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: GlassSecondaryButton(
                                              height: 48,
                                              onPressed: onOpenSettings,
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  const Icon(
                                                    Icons.settings_rounded,
                                                    size: 19,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(appState.tr(
                                                      'Pengaturan',
                                                      'Settings')),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      TextButton.icon(
                                        onPressed: onOpenMenu,
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.white,
                                        ),
                                        icon: const Icon(
                                          Icons.grid_view_rounded,
                                          size: 18,
                                        ),
                                        label: Text(
                                          appState.tr(
                                            'Buka Menu Utama',
                                            'Open Main Menu',
                                          ),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GlassWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backWave = Paint()
      ..color = const Color(0xFF4ADE5C).withValues(alpha: 0.30);
    final frontWave = Paint()
      ..color = const Color(0xFF148244).withValues(alpha: 0.42);

    final path1 = Path()
      ..moveTo(0, size.height * 0.42)
      ..quadraticBezierTo(
          size.width * 0.25, 0, size.width * 0.55, size.height * 0.36)
      ..quadraticBezierTo(
          size.width * 0.85, size.height * 0.68, size.width, size.height * 0.22)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path1, backWave);

    final path2 = Path()
      ..moveTo(0, size.height * 0.64)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.24,
          size.width * 0.72, size.height * 0.58)
      ..quadraticBezierTo(
          size.width * 0.90, size.height * 0.76, size.width, size.height * 0.46)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path2, frontWave);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
