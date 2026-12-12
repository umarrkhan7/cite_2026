import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/home_controller.dart';
import '../../controllers/main_nav_controller.dart';
import '../../controllers/notifications_controller.dart';
import '../../routes/app_routes.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/helpers/format_helper.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/goal_card.dart';
import '../../widgets/round_icon_button.dart';
import '../../widgets/session_tile.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/user_avatar.dart';

/// Home dashboard tab.
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final nav = Get.find<MainNavController>();
    final notifs = Get.find<NotificationsController>();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: controller.load,
        color: c.primary,
        backgroundColor: c.card,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          children: [
            // ---- Top actions ----
            Row(
              children: [
                RoundIconButton(
                  icon: Icons.menu_rounded,
                  onTap: () => Scaffold.of(context).openDrawer(),
                ),
                const Spacer(),
                RoundIconButton(
                  icon: Icons.search_rounded,
                  onTap: nav.openPlaces,
                ),
                const SizedBox(width: 10),
                Obx(
                  () => RoundIconButton(
                    icon: Icons.notifications_none_rounded,
                    showDot: notifs.unreadCount > 0,
                    onTap: () => Get.toNamed(Routes.notifications),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // ---- Greeting + avatar ----
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.greeting,
                        style: context.text.bodyMedium?.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Obx(
                        () => Text(
                          '${AppStrings.hello}, ${controller.displayName} ',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.headlineSmall?.copyWith(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.homeSubtitle,
                        style: context.text.bodyMedium?.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const UserAvatar(size: 76, editable: true),
              ],
            ),
            const SizedBox(height: 22),

            Obx(() {
              final (h, m) = FormatHelper.hoursMinutes(
                controller.focusMinutesToday,
              );
              final loading =
                  controller.isLoading.value &&
                  controller.recentSessions.isEmpty;
              final valueStyle = context.text.titleLarge?.copyWith(
                color: c.textPrimary,
                fontWeight: FontWeight.w800,
              );
              final unitStyle = context.text.bodySmall?.copyWith(
                color: c.textSecondary,
                fontWeight: FontWeight.w600,
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ---- Stat cards ----
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          icon: Icons.check_circle_rounded,
                          iconColor: c.accentSessions,
                          iconBg: c.accentSessionsBg,
                          value: Text(
                            loading ? '-' : '${controller.sessionsToday}',
                            style: valueStyle,
                          ),
                          label: AppStrings.sessionsDone,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          icon: Icons.schedule_rounded,
                          iconColor: c.accentFocus,
                          iconBg: c.accentFocusBg,
                          value: loading
                              ? Text('-', style: valueStyle)
                              : Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: '$h', style: valueStyle),
                                      TextSpan(text: 'h ', style: unitStyle),
                                      TextSpan(text: '$m', style: valueStyle),
                                      TextSpan(text: 'm', style: unitStyle),
                                    ],
                                  ),
                                ),
                          label: AppStrings.focusTime,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          icon: Icons.local_fire_department_rounded,
                          iconColor: c.accentStreak,
                          iconBg: c.accentStreakBg,
                          value: Text(
                            loading ? '-' : '${controller.streak}',
                            style: valueStyle,
                          ),
                          label: AppStrings.dayStreak,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ---- Today's goal ----
                  GoalCard(
                    progress: controller.goalProgress,
                    onTap: nav.openFocus,
                  ),
                  const SizedBox(height: 24),

                  // ---- Recent sessions ----
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppStrings.recentSessions,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium?.copyWith(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            nav.changeTab(MainNavController.progress),
                        child: const Text('${AppStrings.seeAll} ›'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (loading)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: CircularProgressIndicator(color: c.primary),
                      ),
                    )
                  else if (controller.error.value != null)
                    SoftCard(
                      onTap: controller.load,
                      child: Text(
                        '${controller.error.value}\n${AppStrings.retry}',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.error),
                      ),
                    )
                  else if (controller.recentSessions.isEmpty)
                    SoftCard(
                      child: Text(
                        AppStrings.noSessionsYet,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.textSecondary),
                      ),
                    )
                  else
                    ...controller.recentSessions.map(
                      (session) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SessionTile(session: session),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
