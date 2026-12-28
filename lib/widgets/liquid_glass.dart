import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Latar belakang atmosferik bergaya Liquid Glass dengan orb gradien botani
/// agar setiap panel kaca buram memiliki efek refraksi warna & kedalaman.
class LiquidBackground extends StatelessWidget {
  const LiquidBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFE7F6EF),
                Color(0xFFD6ECE9),
                Color(0xFFEBF5EC),
                Color(0xFFCCE9D6),
              ],
              stops: [0.0, 0.35, 0.68, 1.0],
            ),
          ),
        ),
        // Orb hijau zamrud kiri atas
        Positioned(
          top: -90,
          left: -70,
          child: _GlowOrb(
            size: 290,
            color: const Color(0xFF28B872).withValues(alpha: 0.34),
          ),
        ),
        // Orb cyan-aqua kanan atas
        Positioned(
          top: 90,
          right: -95,
          child: _GlowOrb(
            size: 260,
            color: const Color(0xFF39C1B8).withValues(alpha: 0.28),
          ),
        ),
        // Orb emas-matahari lembut tengah kiri
        Positioned(
          top: 320,
          left: -60,
          child: _GlowOrb(
            size: 220,
            color: const Color(0xFFF2C94C).withValues(alpha: 0.20),
          ),
        ),
        // Orb daun segar kanan bawah
        Positioned(
          bottom: -80,
          right: -50,
          child: _GlowOrb(
            size: 320,
            color: const Color(0xFF1D9A54).withValues(alpha: 0.32),
          ),
        ),
        // Orb mint lembut kiri bawah
        Positioned(
          bottom: 60,
          left: -40,
          child: _GlowOrb(
            size: 200,
            color: const Color(0xFF7BE366).withValues(alpha: 0.22),
          ),
        ),
        child,
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}

/// Permukaan kaca buram (Liquid Glass) dengan backdrop blur,
/// gradien tembus pandang, pantulan specular di tepi atas, dan bayangan lembut.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 24,
    this.blur = 18,
    this.tintColor,
    this.borderColor,
    this.opacity = 0.56,
    this.gradient,
    this.shadows,
  });

  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final double blur;
  final Color? tintColor;
  final Color? borderColor;
  final double opacity;
  final Gradient? gradient;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final baseTint = tintColor ?? Colors.white;
    final effectiveGradient = gradient ??
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            baseTint.withValues(alpha: (opacity + 0.16).clamp(0.0, 0.92)),
            baseTint.withValues(alpha: (opacity - 0.14).clamp(0.08, 0.85)),
          ],
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: shadows ??
            [
              BoxShadow(
                color: AppColors.forest.withValues(alpha: 0.10),
                blurRadius: 28,
                offset: const Offset(0, 12),
                spreadRadius: -4,
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.45),
                blurRadius: 6,
                offset: const Offset(-1, -1),
              ),
            ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: CustomPaint(
            foregroundPainter: _SpecularBorderPainter(
              radius: borderRadius,
              borderColor: borderColor,
            ),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: effectiveGradient,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _SpecularBorderPainter extends CustomPainter {
  const _SpecularBorderPainter({required this.radius, this.borderColor});

  final double radius;
  final Color? borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(0.75);

    final rimColor = borderColor ?? Colors.white;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          rimColor.withValues(alpha: 0.94),
          rimColor.withValues(alpha: 0.30),
          rimColor.withValues(alpha: 0.18),
          rimColor.withValues(alpha: 0.68),
        ],
        stops: const [0.0, 0.35, 0.70, 1.0],
      ).createShader(Offset.zero & size);

    canvas.drawRRect(rrect, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _SpecularBorderPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.borderColor != borderColor;
}

/// Tombol utama Liquid Glass berwarna hijau zamrud bercahaya.
class GlassPrimaryButton extends StatelessWidget {
  const GlassPrimaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.height = 54,
    this.borderRadius = 999,
    this.tint = const Color(0xFF148244),
  });

  final VoidCallback? onPressed;
  final Widget child;
  final double height;
  final double borderRadius;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    final radius = BorderRadius.circular(borderRadius);
    return Opacity(
      opacity: disabled ? 0.55 : 1.0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: tint.withValues(alpha: 0.32),
              blurRadius: 18,
              offset: const Offset(0, 8),
              spreadRadius: -2,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onPressed,
                borderRadius: radius,
                child: Ink(
                  height: height,
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color.lerp(tint, Colors.white, 0.16)!
                            .withValues(alpha: 0.90),
                        tint.withValues(alpha: 0.88),
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.45),
                      width: 1.2,
                    ),
                  ),
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                    child: IconTheme.merge(
                      data: const IconThemeData(color: Colors.white, size: 20),
                      child: Center(child: child),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol sekunder kaca putih tembus pandang.
class GlassSecondaryButton extends StatelessWidget {
  const GlassSecondaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.height = 48,
    this.borderRadius = 999,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return GlassSurface(
      borderRadius: borderRadius,
      blur: 14,
      opacity: 0.70,
      padding: EdgeInsets.zero,
      shadows: const [],
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          hoverColor: AppColors.emerald.withValues(alpha: 0.08),
          child: SizedBox(
            height: height,
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                color: AppColors.forest,
                fontWeight: FontWeight.w700,
                fontSize: 14.5,
              ),
              child: IconTheme.merge(
                data: const IconThemeData(color: AppColors.emerald, size: 19),
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Item navigasi untuk Sidebar maupun Bottom Navbar Liquid Glass.
class GlassNavItem {
  const GlassNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badge,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String? badge;
}

/// Bilah navigasi mengambang (floating pill) bergaya Liquid Glass.
class GlassNavBar extends StatelessWidget {
  const GlassNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.items,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<GlassNavItem> items;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset > 0 ? bottomInset : 12),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: GlassSurface(
            borderRadius: 999,
            blur: 24,
            opacity: 0.66,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            shadows: [
              BoxShadow(
                color: AppColors.forest.withValues(alpha: 0.16),
                blurRadius: 30,
                offset: const Offset(0, 12),
                spreadRadius: -4,
              ),
            ],
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _GlassNavButton(
                      item: items[i],
                      selected: i == selectedIndex,
                      onTap: () => onDestinationSelected(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassNavButton extends StatefulWidget {
  const _GlassNavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final GlassNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_GlassNavButton> createState() => _GlassNavButtonState();
}

class _GlassNavButtonState extends State<_GlassNavButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: selected
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.emerald.withValues(alpha: 0.22),
                      AppColors.mint.withValues(alpha: 0.18),
                    ],
                  )
                : null,
            color: !selected && _hovered
                ? AppColors.emerald.withValues(alpha: 0.08)
                : null,
            border: selected
                ? Border.all(
                    color: Colors.white.withValues(alpha: 0.88),
                    width: 1,
                  )
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? widget.item.selectedIcon : widget.item.icon,
                size: 21,
                color: selected ? AppColors.forest : AppColors.muted,
              ),
              const SizedBox(height: 2),
              Text(
                widget.item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? AppColors.forest : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sidebar kaca putih mengambang untuk tampilan desktop / tablet lebar.
class GlassSidebar extends StatelessWidget {
  const GlassSidebar({
    super.key,
    required this.header,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.action,
    this.footer,
  });

  final Widget header;
  final List<GlassNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? action;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 248,
      child: GlassSurface(
        borderRadius: 26,
        blur: 22,
        opacity: 0.58,
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: header,
            ),
            if (action != null) ...[
              const SizedBox(height: 18),
              action!,
            ],
            const SizedBox(height: 18),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    _SidebarTile(
                      item: items[i],
                      selected: i == selectedIndex,
                      onTap: () => onSelected(i),
                    ),
                    const SizedBox(height: 6),
                  ],
                ],
              ),
            ),
            if (footer != null) ...[
              Divider(color: Colors.white.withValues(alpha: 0.65)),
              const SizedBox(height: 8),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}

class _SidebarTile extends StatefulWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final GlassNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_SidebarTile> createState() => _SidebarTileState();
}

class _SidebarTileState extends State<_SidebarTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: selected
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.emerald.withValues(alpha: 0.22),
                      AppColors.mint.withValues(alpha: 0.16),
                    ],
                  )
                : null,
            color: !selected && _hovered
                ? Colors.white.withValues(alpha: 0.45)
                : null,
            border: selected
                ? Border.all(color: Colors.white.withValues(alpha: 0.90))
                : Border.all(color: Colors.transparent),
          ),
          child: Row(
            children: [
              Icon(
                selected ? widget.item.selectedIcon : widget.item.icon,
                size: 21,
                color: selected ? AppColors.forest : AppColors.emerald,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.item.label,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? AppColors.forest : AppColors.ink,
                  ),
                ),
              ),
              if (widget.item.badge != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.emerald,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    widget.item.badge!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol ikon kaca bulat kecil untuk navbar.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 40,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: Colors.white.withValues(alpha: 0.62),
        shape: CircleBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.92)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          hoverColor: AppColors.emerald.withValues(alpha: 0.12),
          onTap: onPressed,
          child: Tooltip(
            message: tooltip ?? '',
            child: Icon(icon, size: 20, color: AppColors.forest),
          ),
        ),
      ),
    );
  }
}
