import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../repo/profile_repo.dart';
import '../../services/theme_service.dart';
import '../../services/user_service.dart';
import '../../utils/colors/app_colors.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/helpers/snackbar_helper.dart';
import '../../utils/helpers/validators.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/password_field.dart';
import '../../widgets/section_header.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/user_avatar.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final _repo = ProfileRepo();
  final _users = Get.find<UserService>();
  final _theme = Get.find<ThemeService>();
  final _nameKey = GlobalKey<FormState>();
  final _passKey = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: _users.profile.value?.displayName ?? '',
  );
  final _old = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _savingName = false, _savingPass = false;

  Future<void> _saveName() async {
    if (!(_nameKey.currentState?.validate() ?? false)) return;
    setState(() => _savingName = true);
    try {
      await _repo.updateName(_name.text);
      await _users.refreshProfile();
      AppSnackbar.success(AppStrings.profileSaved);
    } catch (e) {
      AppSnackbar.error(e.toString());
    } finally {
      if (mounted) setState(() => _savingName = false);
    }
  }

  Future<void> _savePass() async {
    if (!(_passKey.currentState?.validate() ?? false)) return;
    setState(() => _savingPass = true);
    try {
      await _repo.changePassword(_old.text, _pass.text);
      _old.clear();
      _pass.clear();
      _confirm.clear();
      AppSnackbar.success(AppStrings.passwordChanged);
    } catch (e) {
      AppSnackbar.error(e.toString());
    } finally {
      if (mounted) setState(() => _savingPass = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _old.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settings)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(child: UserAvatar(size: 110, editable: true)),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: _users.pickAvatar,
              icon: const Icon(Icons.photo_library_rounded),
              label: const Text(AppStrings.changePhoto),
            ),
          ),
          const SectionHeader(AppStrings.theme),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text(AppStrings.light),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text(AppStrings.dark),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text(AppStrings.system),
                      ),
                    ],
                    selected: {_theme.mode.value},
                    onSelectionChanged: (s) => _theme.setMode(s.first),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppStrings.accentColour,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Obx(
                  () => Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (var i = 0; i < AppColors.accents.length; i++)
                        GestureDetector(
                          onTap: () => _users
                              .setAccent(i)
                              .catchError(
                                (e) => AppSnackbar.error(e.toString()),
                              ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.accents[i],
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _theme.accent.value == i
                                    ? c.textPrimary
                                    : AppColors.transparent,
                                width: 3,
                              ),
                            ),
                            child: _theme.accent.value == i
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: AppColors.white,
                                  )
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(AppStrings.profile),
          SoftCard(
            child: Form(
              key: _nameKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _name,
                    validator: Validators.name,
                    decoration: const InputDecoration(
                      labelText: AppStrings.name,
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: _users.profile.value?.email ?? '',
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: AppStrings.email,
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _savingName ? null : _saveName,
                    child: Text(_savingName ? '...' : AppStrings.saveProfile),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(AppStrings.security),
          SoftCard(
            child: Form(
              key: _passKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PasswordField(
                    controller: _old,
                    label: AppStrings.oldPassword,
                    validator: Validators.required,
                    icon: Icons.lock_outline,
                  ),
                  const SizedBox(height: 12),
                  PasswordField(
                    controller: _pass,
                    label: AppStrings.newPassword,
                    validator: Validators.password,
                    icon: Icons.key_rounded,
                  ),
                  const SizedBox(height: 12),
                  PasswordField(
                    controller: _confirm,
                    label: AppStrings.confirmPassword,
                    validator: Validators.confirm(() => _pass.text),
                    icon: Icons.lock_reset_outlined,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _savingPass ? null : _savePass,
                    child: Text(
                      _savingPass ? '...' : AppStrings.changePassword,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
