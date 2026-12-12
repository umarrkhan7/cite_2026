import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/splash_controller.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/strings/app_strings.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(gradient: c.primaryGradient),
        child: Stack(
          children: [
            // Soft floating bubbles in the background.
            _Bubble(top: -60, left: -40, size: 200, color: c.onPrimary),
            _Bubble(bottom: -80, right: -50, size: 260, color: c.onPrimary),
            _Bubble(top: 140, right: 30, size: 60, color: c.onPrimary),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: controller.logoScale,
                    child: const _Logo(),
                  ),
                  const SizedBox(height: 28),
                  FadeTransition(
                    opacity: controller.titleFade,
                    child: SlideTransition(
                      position: controller.titleSlide,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            AppStrings.appName,
                            maxLines: 1,
                            style: context.text.headlineLarge?.copyWith(
                              color: c.onPrimary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeTransition(
                    opacity: controller.taglineFade,
                    child: Column(
                      children: [
                        Text(
                          AppStrings.appTagline,
                          style: context.text.titleMedium?.copyWith(
                            color: c.onPrimary.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 40),
                        SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: c.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Glassy round badge with an hourglass that keeps slowly rotating.
class _Logo extends StatefulWidget {
  const _Logo();

  @override
  State<_Logo> createState() => _LogoState();
}

class _LogoState extends State<_Logo> with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 132,
      height: 132,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.onPrimary.withValues(alpha: 0.18),
        border: Border.all(
          color: c.onPrimary.withValues(alpha: 0.35),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: c.shadowDark,
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(shape: BoxShape.circle, color: c.onPrimary),
          child: AnimatedBuilder(
            animation: _spin,
            builder: (_, child) {
              // Pause on each half turn so it feels like an hourglass flip.
              final t = Curves.easeInOutBack.transform((_spin.value * 2) % 1.0);
              final turns = (_spin.value * 2).floor() + t;
              return Transform.rotate(angle: turns * math.pi, child: child);
            },
            child: Icon(
              Icons.hourglass_bottom_rounded,
              size: 46,
              color: c.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.size,
    required this.color,
    this.top,
    this.left,
    this.right,
    this.bottom,
  });
  final double size;
  final Color color;
  final double? top, left, right, bottom;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.08),
        ),
      ),
    );
  }
}
