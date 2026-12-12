import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/helpers/dialog_helper.dart';
import '../../utils/helpers/validators.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/soft_card.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) DialogHelper.confirmExit();
      },
      child: Scaffold(
        body: SingleChildScrollView(
          child: Form(
            key: controller.formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Obx(() {
              final signUp = controller.isSignUp.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ---- Header: logo + title, always fully above the card ----
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      MediaQuery.of(context).padding.top + 36,
                      24,
                      72,
                    ),
                    decoration: BoxDecoration(
                      gradient: c.primaryGradient,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(40),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.onPrimary.withValues(alpha: 0.2),
                          ),
                          child: Icon(
                            Icons.hourglass_bottom_rounded,
                            size: 40,
                            color: c.onPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            AppStrings.appName,
                            maxLines: 1,
                            style: context.text.headlineMedium?.copyWith(
                              color: c.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppStrings.appTagline,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: c.onPrimary.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Card overlaps only the empty bottom of the header.
                  Transform.translate(
                    offset: const Offset(0, -44),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SoftCard(
                        padding: const EdgeInsets.all(22),
                        radius: 28,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              signUp
                                  ? AppStrings.createAccount
                                  : AppStrings.welcomeBack,
                              textAlign: TextAlign.center,
                              style: context.text.titleLarge?.copyWith(
                                color: c.textPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              signUp
                                  ? AppStrings.signUpSubtitle
                                  : AppStrings.loginSubtitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: c.textSecondary),
                            ),
                            const SizedBox(height: 22),
                            if (signUp) ...[
                              AppTextField(
                                controller: controller.nameCtrl,
                                label: AppStrings.name,
                                prefixIcon: Icons.person_outline,
                                validator: Validators.name,
                              ),
                              const SizedBox(height: 14),
                            ],
                            AppTextField(
                              controller: controller.emailCtrl,
                              label: AppStrings.email,
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: Validators.email,
                            ),
                            const SizedBox(height: 14),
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
                            if (signUp) ...[
                              const SizedBox(height: 14),
                              AppTextField(
                                controller: controller.confirmCtrl,
                                label: AppStrings.confirmPassword,
                                prefixIcon: Icons.lock_reset_outlined,
                                obscureText: controller.obscurePassword.value,
                                validator: Validators.confirm(
                                  () => controller.passwordCtrl.text,
                                ),
                              ),
                            ],
                            const SizedBox(height: 22),
                            AppButton(
                              label: signUp
                                  ? AppStrings.signUp
                                  : AppStrings.login,
                              isLoading: controller.isLoading.value,
                              onPressed: controller.submit,
                            ),
                            const SizedBox(height: 6),
                            TextButton(
                              onPressed: controller.toggleMode,
                              child: Text(
                                signUp
                                    ? AppStrings.haveAccount
                                    : AppStrings.noAccount,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
