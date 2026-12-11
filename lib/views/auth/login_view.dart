import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../utils/colors/app_colors.dart';
import '../../utils/helpers/validators.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: controller.formKey,
              child: Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      AppStrings.appName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      controller.isSignUp.value
                          ? AppStrings.signUp
                          : AppStrings.login,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 32),
                    AppTextField(
                      controller: controller.emailCtrl,
                      label: AppStrings.email,
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: controller.passwordCtrl,
                      label: AppStrings.password,
                      prefixIcon: Icons.lock_outline,
                      obscureText: controller.obscurePassword.value,
                      validator: Validators.password,
                      suffixIcon: IconButton(
                        onPressed: controller.togglePassword,
                        icon: Icon(
                          controller.obscurePassword.value
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      label: controller.isSignUp.value
                          ? AppStrings.signUp
                          : AppStrings.login,
                      isLoading: controller.isLoading.value,
                      onPressed: controller.submit,
                    ),
                    TextButton(
                      onPressed: controller.toggleMode,
                      child: Text(
                        controller.isSignUp.value
                            ? AppStrings.haveAccount
                            : AppStrings.noAccount,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
