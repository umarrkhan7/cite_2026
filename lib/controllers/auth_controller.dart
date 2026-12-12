import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../repo/auth_repo.dart';
import '../routes/app_routes.dart';
import '../services/user_service.dart';
import '../utils/helpers/snackbar_helper.dart';
import '../utils/strings/app_strings.dart';

class AuthController extends GetxController {
  AuthController(this._authRepo);
  final AuthRepo _authRepo;
  UserService get _users => Get.find<UserService>();

  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  final isLoading = false.obs;
  final isSignUp = false.obs;
  final obscurePassword = true.obs;

  void toggleMode() {
    isSignUp.toggle();
    formKey.currentState?.reset();
  }

  void togglePassword() => obscurePassword.toggle();

  Future<void> submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(formKey.currentState?.validate() ?? false)) return;
    isLoading.value = true;
    try {
      final email = emailCtrl.text.trim();
      final password = passwordCtrl.text;
      if (isSignUp.value) {
        final res = await _authRepo.signUp(
          email: email,
          password: password,
          displayName: nameCtrl.text.trim(),
        );
        if (res.session == null) {
          AppSnackbar.success(AppStrings.checkEmail);
          isSignUp.value = false;
          return;
        }
      } else {
        await _authRepo.signIn(email: email, password: password);
      }
      await _routeByRole();
    } catch (e) {
      AppSnackbar.error(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Students -> Home, admins -> Admin dashboard (profiles.is_admin).
  Future<void> _routeByRole() async {
    final profile = await _users.load();
    if (profile == null) {
      AppSnackbar.error(AppStrings.profileMissing);
      await _authRepo.signOut();
      return;
    }
    if (!profile.isActive) {
      await _authRepo.signOut();
      _users.clear();
      AppSnackbar.error(AppStrings.accountDeactivated);
      return;
    }
    Get.offAllNamed(profile.isAdmin ? Routes.admin : Routes.home);
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmCtrl.dispose();
    super.onClose();
  }
}
