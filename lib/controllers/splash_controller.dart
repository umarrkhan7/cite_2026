import 'package:flutter/animation.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/supabase_service.dart';
import '../services/user_service.dart';

/// Drives the splash animation, then routes to login or home.
class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late final AnimationController anim;

  /// 0.00-0.45: logo pops in.
  late final Animation<double> logoScale;

  /// 0.30-0.70: title slides up and fades in.
  late final Animation<double> titleFade;
  late final Animation<Offset> titleSlide;

  /// 0.60-1.00: tagline and loader fade in.
  late final Animation<double> taglineFade;

  @override
  void onInit() {
    super.onInit();
    anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    logoScale = CurvedAnimation(
      parent: anim,
      curve: const Interval(0.0, 0.45, curve: Curves.elasticOut),
    );
    titleFade = CurvedAnimation(
      parent: anim,
      curve: const Interval(0.30, 0.70, curve: Curves.easeOut),
    );
    titleSlide = Tween<Offset>(begin: const Offset(0, 0.6), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: anim,
            curve: const Interval(0.30, 0.70, curve: Curves.easeOutCubic),
          ),
        );
    taglineFade = CurvedAnimation(
      parent: anim,
      curve: const Interval(0.60, 1.0, curve: Curves.easeIn),
    );
  }

  @override
  void onReady() {
    super.onReady();
    _run();
  }

  Future<void> _run() async {
    final users = Get.find<UserService>();
    // Load the profile while the animation plays, to know user vs admin.
    final profileLoad = SupabaseService.isLoggedIn
        ? users.load(applyTheme: false).catchError((_) => null)
        : Future.value(null);
    await anim.forward();
    await Future.delayed(const Duration(milliseconds: 600));
    await profileLoad;
    if (SupabaseService.isLoggedIn &&
        users.profile.value != null &&
        !users.profile.value!.isActive) {
      await SupabaseService.auth.signOut();
      users.clear();
    }
    if (!SupabaseService.isLoggedIn) {
      Get.offAllNamed(Routes.login);
    } else {
      Get.offAllNamed(users.homeRoute);
      // Splash keeps brand colours; the user's accent starts after it.
      users.applyUserAccent();
    }
  }

  @override
  void onClose() {
    anim.dispose();
    super.onClose();
  }
}
