import 'package:flutter/material.dart';

import '../models/prediction.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/rice_logo.dart';

class MenuHomePage extends StatelessWidget {
  const MenuHomePage({
    super.key,
    required this.appState,
    required this.glcmStatus,
    required this.cnnStatus,
    required this.onOpenDetection,
    required this.onSelectTab,
  });

  final AppState appState;
  final ModelStatus glcmStatus;
  final ModelStatus cnnStatus;
  final VoidCallback onOpenDetection;
  final void Function(int tabIndex) onSelectTab;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final isWide = MediaQuery.sizeOf(context).width >= 860;
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isWide ? 920 : 640),
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 10, 16, isWide ? 28 : 108),
              children: [
                // Banner Selamat Datang bergaya Liquid Emerald Glass
                GlassSurface(
                  borderRadius: 28,
                  blur: 22,
                  padding: const EdgeInsets.all(20),
                  borderColor: Colors.white,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF1F9E55).withValues(alpha: 0.88),
                      const Color(0xFF0E6A3A).withValues(alpha: 0.86),
                      const Color(0xFF1A8E7A).withValues(alpha: 0.84),
                    ],
                  ),
                  shadows: [
                    BoxShadow(
                      color: AppColors.emerald.withValues(alpha: 0.28),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                      spreadRadius: -4,
                    ),
                  ],
                  child: Row(
                    children: [
                      const RiceLogo(size: 64),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appState.tr(
                                'Selamat Datang, ${appState.profileName}!',
                                'Welcome, ${appState.profileName}!',
                              ),
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              appState.tr(
                                'Kenali penyakit daun padi dengan mudah dan cepat.',
                                'Identify rice leaf diseases easily and quickly.',
                              ),
                              style: TextStyle(
                                fontSize: 13.5,
                                color: Colors.white.withValues(alpha: 0.92),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 680 ? 4 : 2;
                    return GridView.count(
                      crossAxisCount: cols,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: cols == 4 ? 0.98 : 1.08,
                      children: [
                        _MenuGridCard(
                          icon: Icons.photo_camera_rounded,
                          accent: const Color(0xFF148244),
                          label: appState.tr(
                            'Deteksi\nPenyakit',
                            'Disease\nDetection',
                          ),
                          onTap: onOpenDetection,
                        ),
                        _MenuGridCard(
                          icon: Icons.menu_book_rounded,
                          accent: const Color(0xFF1F8E86),
                          label: appState.tr(
                            'Informasi\nPenyakit',
                            'Disease\nInfo',
                          ),
                          onTap: () => onSelectTab(2),
                        ),
                        _MenuGridCard(
                          icon: Icons.bar_chart_rounded,
                          accent: const Color(0xFF2E9A4E),
                          label: appState.tr(
                            'Riwayat\nDeteksi',
                            'Detection\nHistory',
                          ),
                          badge: appState.history.isEmpty
                              ? null
                              : '${appState.history.length}',
                          onTap: () => onSelectTab(1),
                        ),
                        _MenuGridCard(
                          icon: Icons.settings_rounded,
                          accent: const Color(0xFF3E6F62),
                          label: appState.tr('Pengaturan', 'Settings'),
                          onTap: () => onSelectTab(3),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MenuGridCard extends StatefulWidget {
  const _MenuGridCard({
    required this.icon,
    required this.accent,
    required this.label,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final Color accent;
  final String label;
  final VoidCallback onTap;
  final String? badge;

  @override
  State<_MenuGridCard> createState() => _MenuGridCardState();
}

class _MenuGridCardState extends State<_MenuGridCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GlassSurface(
        borderRadius: 26,
        blur: 20,
        opacity: _hovered ? 0.72 : 0.56,
        padding: EdgeInsets.zero,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                widget.accent.withValues(alpha: 0.20),
                                widget.accent.withValues(alpha: 0.08),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.9),
                              width: 1.2,
                            ),
                          ),
                          child: Icon(widget.icon,
                              size: 29, color: widget.accent),
                        ),
                        const SizedBox(height: 11),
                        Text(
                          widget.label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: AppColors.forest,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.badge != null)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.emerald.withValues(alpha: 0.90),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                        child: Text(
                          widget.badge!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
