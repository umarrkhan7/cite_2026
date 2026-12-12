import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/helpers/dialog_helper.dart';
import '../routes/app_routes.dart';
import '../services/theme_service.dart';
import '../services/user_service.dart';
import '../utils/helpers/context_ext.dart';
import '../utils/strings/app_strings.dart';
import '../views/info/info_view.dart';
import 'user_avatar.dart';

/// Left drawer for students and admins (FAQs for students only).
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _go(Widget page) {
    Get.back();
    Get.to(() => page);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final users = Get.find<UserService>();
    final theme = Get.find<ThemeService>();
    final isAdmin = users.isAdmin;
    return Drawer(
      backgroundColor: c.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(32)),
      ),
      child: Column(
        children: [
          // ---- Header ----
          Obx(() {
            final p = users.profile.value;
            final name = (p?.displayName.isNotEmpty ?? false)
                ? p!.displayName
                : AppStrings.student;
            return Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                22,
                MediaQuery.of(context).padding.top + 24,
                22,
                22,
              ),
              decoration: BoxDecoration(
                gradient: c.primaryGradient,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                  bottomLeft: Radius.circular(32),
                ),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    right: -40,
                    top: -40,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.onPrimary.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const UserAvatar(size: 80, editable: true),
                      const SizedBox(height: 14),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.headlineSmall?.copyWith(
                          color: c.onPrimary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        p?.email ?? '',
                        style: TextStyle(
                          color: c.onPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (isAdmin)
                        const _Chip(
                          Icons.admin_panel_settings_rounded,
                          AppStrings.admin,
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _Chip(
                              Icons.star_rounded,
                              '${p?.points ?? 0} ${AppStrings.points}',
                            ),
                            _Chip(
                              Icons.local_fire_department_rounded,
                              '${p?.liveStreak ?? 0} ${AppStrings.dayStreak.toLowerCase()}',
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
              children: [
                const _Label(AppStrings.theme),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: c.softShadow,
                  ),
                  child: Obx(
                    () => Row(
                      children: [
                        for (final m in [
                          (
                            ThemeMode.light,
                            Icons.light_mode_rounded,
                            AppStrings.light,
                          ),
                          (
                            ThemeMode.dark,
                            Icons.dark_mode_rounded,
                            AppStrings.dark,
                          ),
                          (
                            ThemeMode.system,
                            Icons.phone_android_rounded,
                            AppStrings.system,
                          ),
                        ])
                          Expanded(
                            child: GestureDetector(
                              onTap: () => theme.setMode(m.$1),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  gradient: theme.mode.value == m.$1
                                      ? c.primaryGradient
                                      : null,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      m.$2,
                                      size: 20,
                                      color: theme.mode.value == m.$1
                                          ? c.onPrimary
                                          : c.textSecondary,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      m.$3,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: theme.mode.value == m.$1
                                            ? c.onPrimary
                                            : c.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const _Label(AppStrings.account),
                _Item(
                  icon: Icons.settings_rounded,
                  label: AppStrings.settings,
                  onTap: () {
                    Get.back();
                    Get.toNamed(Routes.settings);
                  },
                ),
                const SizedBox(height: 18),
                const _Label(AppStrings.general),
                if (!isAdmin)
                  _Item(
                    icon: Icons.help_rounded,
                    label: AppStrings.faqs,
                    onTap: () => _go(InfoView.faqs),
                  ),
                _Item(
                  icon: Icons.privacy_tip_rounded,
                  label: AppStrings.privacyPolicy,
                  onTap: () => _go(InfoView.privacy),
                ),
                _Item(
                  icon: Icons.info_rounded,
                  label: AppStrings.aboutApp,
                  onTap: () => _go(InfoView.about),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Column(
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.error,
                      side: BorderSide(color: c.error),
                      minimumSize: const Size.fromHeight(50),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: DialogHelper.logout,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text(AppStrings.logout),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${AppStrings.appName} · ${AppStrings.appVersion}',
                    style: TextStyle(color: c.textMuted, fontSize: 12),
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

class _Chip extends StatelessWidget {
  const _Chip(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.onPrimary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: c.onPrimary),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(color: c.onPrimary, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 6, bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: TextStyle(
        color: context.colors.textMuted,
        fontSize: 12,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: c.accentFocusBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: c.accentFocus, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
