import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../repo/auth_repo.dart';
import '../routes/app_routes.dart';
import '../utils/helpers/snackbar_helper.dart';
import '../utils/strings/app_strings.dart';

class AuthController extends GetxController {
  AuthController(this._authRepo);
  final AuthRepo _authRepo;

  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  final isLoading = false.obs;
  final isSignUp = false.obs;
  final obscurePassword = true.obs;

  void toggleMode() => isSignUp.toggle();
  void togglePassword() => obscurePassword.toggle();

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    isLoading.value = true;
    try {
      final email = emailCtrl.text.trim();
      final password = passwordCtrl.text;
      if (isSignUp.value) {
        final res = await _authRepo.signUp(email: email, password: password);
        if (res.session == null) {
          AppSnackbar.success(AppStrings.checkEmail);
          isSignUp.value = false;
          return;
        }
      } else {
        await _authRepo.signIn(email: email, password: password);
      }
      Get.offAllNamed(Routes.home);
    } catch (e) {
      AppSnackbar.error(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}
