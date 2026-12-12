import 'package:flutter/material.dart';

import '../utils/helpers/context_ext.dart';
import '../utils/strings/app_strings.dart';
import 'soft_card.dart';

/// Blue gradient "Today's Goal" card with a progress bar.
class GoalCard extends StatelessWidget {
  const GoalCard({super.key, required this.progress, this.onTap});

  /// 0.0 - 1.0
  final double progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final pct = (progress * 100).round();
    final done = progress >= 1;
    return SoftCard(
      gradient: c.primaryGradient,
      radius: 26,
      padding: const EdgeInsets.all(20),
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Decorative soft circles (like the inspiration's mountain art).
          Positioned(
            right: -40,
            top: -50,
            child: _Circle(size: 150, color: c.onPrimary, alpha: 0.10),
          ),
          Positioned(
            right: 30,
            bottom: -60,
            child: _Circle(size: 110, color: c.onPrimary, alpha: 0.07),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.track_changes_rounded,
                    size: 18,
                    color: c.onPrimary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    AppStrings.todaysGoal,
                    style: context.text.bodyMedium?.copyWith(
                      color: c.onPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: c.onPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.chevron_right_rounded, color: c.primary),
                  ),
                ],
              ),
              Text(
                done ? AppStrings.goalReached : AppStrings.keepGoing,
                style: context.text.headlineSmall?.copyWith(
                  color: c.onPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${AppStrings.goalCloserPrefix}$pct${AppStrings.goalCloserSuffix}',
                style: context.text.bodyMedium?.copyWith(
                  color: c.onPrimary.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, _) => ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: v,
                          minHeight: 10,
                          backgroundColor: c.progressTrack,
                          color: c.progressFill,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$pct%',
                    style: context.text.bodyMedium?.copyWith(
                      color: c.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.color, required this.alpha});
  final double size;
  final Color color;
  final double alpha;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color.withValues(alpha: alpha),
    ),
  );
}
