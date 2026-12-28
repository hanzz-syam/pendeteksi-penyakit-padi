import 'package:flutter/material.dart';

import '../config.dart';
import '../theme/app_theme.dart';

/// Emblem logo PadiScan dari `assets/logo_padi.webp`.
/// Set [framed] = false agar tampil bersih tanpa lingkaran/kotak (seperti di
/// halaman awal), atau true untuk menampilkan bingkai orb kaca putih.
class RiceLogo extends StatelessWidget {
  const RiceLogo({super.key, this.size = 76, this.framed = true});

  final double size;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      kLogoAsset,
      width: framed ? null : size,
      height: framed ? null : size,
      fit: BoxFit.contain,
      cacheWidth: 360,
      errorBuilder: (_, _, _) => Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.secondaryGreen, AppColors.deepForest],
          ),
        ),
        child: Icon(
          Icons.grass_rounded,
          size: size * 0.48,
          color: Colors.white,
        ),
      ),
    );

    if (!framed) {
      return SizedBox(width: size, height: size, child: image);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.90),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.glassShadow,
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: Padding(
          padding: EdgeInsets.all(size * 0.08),
          child: image,
        ),
      ),
    );
  }
}
