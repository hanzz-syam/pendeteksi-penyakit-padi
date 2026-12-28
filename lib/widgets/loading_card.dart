import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'common.dart';

class LoadingCard extends StatefulWidget {
  const LoadingCard({super.key, required this.stage});

  final String stage;

  @override
  State<LoadingCard> createState() => _LoadingCardState();
}

class _LoadingCardState extends State<LoadingCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Column(
        children: [
          ScaleTransition(
            scale: Tween(begin: 0.88, end: 1.08).animate(
              CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
            ),
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.softSage.withValues(alpha: 0.85),
                border: Border.all(color: AppColors.glassBorder, width: 1.2),
              ),
              child: const Icon(Icons.eco_rounded,
                  size: 30, color: AppColors.primaryGreen),
            ),
          ),
          const SizedBox(height: 14),
          Text(widget.stage,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          const LinearProgressIndicator(
            minHeight: 6,
            borderRadius: BorderRadius.all(Radius.circular(6)),
            backgroundColor: AppColors.sage,
          ),
        ],
      ),
    );
  }
}
