import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/supabase_service.dart';

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    _route();
  }

  Future<void> _route() async {
    await Future.delayed(const Duration(milliseconds: 800));
    Get.offAllNamed(SupabaseService.isLoggedIn ? Routes.home : Routes.login);
  }
}
