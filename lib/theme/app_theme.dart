import 'package:flutter/material.dart';

abstract final class AppColors {
  static const emerald = Color(0xFF148244);
  static const forest = Color(0xFF0A4D31);
  static const mint = Color(0xFF34C77B);
  static const aqua = Color(0xFF2CB5AA);
  static const sage = Color(0xFFDDF1E6);
  static const background = Color(0xFFE7F6EF);
  static const secondaryBackground = Color(0xFFD6ECE9);
  static const ink = Color(0xFF10241B);
  static const muted = Color(0xFF476255);
  static const amber = Color(0xFFB7791F);
  static const amberSoft = Color(0xAAFFF3D6);

  // Alias agar semua komponen tetap sinkron
  static const primaryGreen = emerald;
  static const secondaryGreen = Color(0xFF1F9E55);
  static const accentGreen = mint;
  static const deepForest = forest;
  static const softSage = sage;
  static const whiteGlass = Color.fromRGBO(255, 255, 255, 0.62);
  static const glassBorder = Color.fromRGBO(255, 255, 255, 0.85);
  static const glassShadow = Color.fromRGBO(10, 77, 49, 0.12);
  static const softGreenBorder = Color.fromRGBO(255, 255, 255, 0.85);

  /// Warna pembeda antar model.
  static const glcm = Color(0xFF8A6414);
  static const glcmSoft = Color(0x88FBF1D9);
  static const cnn = emerald;
  static const cnnSoft = Color(0x88D7F3E3);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.emerald).copyWith(
    primary: AppColors.emerald,
    onPrimary: Colors.white,
    surface: Colors.transparent,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.muted,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  return base.copyWith(
    scaffoldBackgroundColor: Colors.transparent,
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    iconTheme: const IconThemeData(color: AppColors.forest),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.ink,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xEBF4FBF7),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: const BorderSide(color: Colors.white, width: 1.2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xD90A4D31),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xE6148244),
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.56),
        foregroundColor: AppColors.forest,
        minimumSize: const Size.fromHeight(54),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.90), width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.white;
        return AppColors.muted;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.emerald;
        return AppColors.sage.withValues(alpha: 0.78);
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.transparent;
        return Colors.white.withValues(alpha: 0.85);
      }),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.emerald.withValues(alpha: 0.18);
          }
          return Colors.white.withValues(alpha: 0.58);
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.forest;
          return AppColors.muted;
        }),
        side: WidgetStateProperty.all(
          BorderSide(color: Colors.white.withValues(alpha: 0.88)),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.65),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.9)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.emerald, width: 1.4),
      ),
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      iconColor: AppColors.forest,
      collapsedIconColor: AppColors.muted,
      textColor: AppColors.ink,
      collapsedTextColor: AppColors.ink,
      shape: Border(),
      collapsedShape: Border(),
    ),
  );
}
