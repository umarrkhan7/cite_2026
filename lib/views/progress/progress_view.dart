import 'package:flutter/material.dart' hide Badge;
import 'package:get/get.dart';

import '../../controllers/progress_controller.dart';
import '../../services/supabase_service.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/helpers/validators.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/bar_chart.dart';
import '../../widgets/section_header.dart';
import '../../widgets/session_tile.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/state_message.dart';
import '../../widgets/stat_card.dart';

class ProgressView extends GetView<ProgressController> {
  const ProgressView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: controller.load,
        child: Obx(() {
          final p = controller.profile;
          final valueStyle = context.text.titleLarge?.copyWith(
            color: c.textPrimary,
            fontWeight: FontWeight.w800,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            children: [
              Text(
                AppStrings.progress,
                style: context.text.headlineSmall?.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              if (controller.error.value != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: StateMessage(
                    icon: Icons.cloud_off_rounded,
                    message: controller.error.value!,
                    isError: true,
                    actionLabel: AppStrings.retry,
                    onAction: controller.load,
                  ),
                ),
              // ---- Daily goal ring ----
              SoftCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    SizedBox(
                      width: 110,
                      height: 110,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: controller.goalProgress,
                            strokeWidth: 11,
                            strokeCap: StrokeCap.round,
                            backgroundColor: c.cardAlt,
                            color: c.primary,
                          ),
                          Center(
                            child: Text(
                              '${(controller.goalProgress * 100).round()}%',
                              style: valueStyle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.todayFocus,
                            style: TextStyle(color: c.textSecondary),
                          ),
                          Text(
                            '${controller.todayMinutes} / ${controller.goal} ${AppStrings.minutes}',
                            style: valueStyle,
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () => _editGoal(context),
                            icon: const Icon(Icons.edit_rounded, size: 18),
                            label: const Text(AppStrings.editGoal),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.star_rounded,
                      iconColor: c.accentFocus,
                      iconBg: c.accentFocusBg,
                      value: Text('${p?.points ?? 0}', style: valueStyle),
                      label: AppStrings.totalPoints,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.local_fire_department_rounded,
                      iconColor: c.accentStreak,
                      iconBg: c.accentStreakBg,
                      value: Text('${p?.liveStreak ?? 0}', style: valueStyle),
                      label: AppStrings.dayStreak,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.military_tech_rounded,
                      iconColor: c.accentSessions,
                      iconBg: c.accentSessionsBg,
                      value: Text('${p?.bestStreak ?? 0}', style: valueStyle),
                      label: AppStrings.bestStreak,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // ---- Weekly productivity ----
              const SectionHeader(AppStrings.thisWeek),
              SoftCard(
                child: Builder(
                  builder: (_) {
                    final w = controller.week;
                    final total = w.fold<int>(0, (s, e) => s + e.$2);
                    final best = w.reduce((a, b) => a.$2 >= b.$2 ? a : b);
                    Widget stat(String label, String value) => Expanded(
                      child: Column(
                        children: [
                          Text(value, style: valueStyle),
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                    return Column(
                      children: [
                        SimpleBarChart(
                          height: 150,
                          bars: w
                              .map((e) => BarData(e.$1, e.$2.toDouble()))
                              .toList(),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            stat(AppStrings.weeklyTotal, '$total'),
                            stat(
                              AppStrings.dailyAverage,
                              (total / 7).toStringAsFixed(0),
                            ),
                            stat(
                              AppStrings.bestDay,
                              best.$2 == 0 ? '-' : best.$1,
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              // ---- Badges ----
              const SectionHeader(AppStrings.badges),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1,
                children: controller.badges
                    .map((b) => _BadgeTile(badge: b))
                    .toList(),
              ),
              const SizedBox(height: 16),
              // ---- Leaderboard ----
              const SectionHeader(AppStrings.leaderboard),
              SoftCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    for (var i = 0; i < controller.leaderboard.length; i++)
                      _LeaderRow(
                        rank: i + 1,
                        name:
                            controller.leaderboard[i].userId ==
                                SupabaseService.currentUser?.id
                            ? '${controller.leaderboard[i].name} (${AppStrings.you})'
                            : controller.leaderboard[i].name,
                        points: controller.leaderboard[i].points,
                        highlight:
                            controller.leaderboard[i].userId ==
                            SupabaseService.currentUser?.id,
                      ),
                    if (controller.leaderboard.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          controller.isLoading.value ? '...' : '-',
                          style: TextStyle(color: c.textMuted),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // ---- History ----
              const SectionHeader(AppStrings.history),
              if (controller.isLoading.value && controller.history.isEmpty)
                const LoadingBlock()
              else if (controller.history.isEmpty)
                const StateMessage(
                  icon: Icons.timer_outlined,
                  message: AppStrings.noSessionsYet,
                )
              else
                ...controller.history.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SessionTile(session: s),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  void _editGoal(BuildContext context) {
    controller.goalCtrl.text = '${controller.goal}';
    Get.dialog(
      AlertDialog(
        title: const Text(AppStrings.editGoal),
        content: Form(
          key: controller.goalFormKey,
          child: TextFormField(
            controller: controller.goalCtrl,
            keyboardType: TextInputType.number,
            autofocus: true,
            validator: Validators.goal,
            decoration: const InputDecoration(
              labelText: AppStrings.goalMinutes,
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text(AppStrings.no)),
          TextButton(
            onPressed: () async {
              if (await controller.saveGoal()) Get.back();
            },
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge});
  final Badge badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Opacity(
      opacity: badge.unlocked ? 1 : 0.45,
      child: SoftCard(
        padding: const EdgeInsets.all(8),
        onTap: () => Get.dialog(
          AlertDialog(
            icon: Icon(
              badge.unlocked ? badge.icon : Icons.lock_rounded,
              size: 40,
              color: badge.unlocked ? c.primary : c.textMuted,
            ),
            title: Text(badge.title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  badge.unlocked ? AppStrings.earned : AppStrings.locked,
                  style: TextStyle(
                    color: badge.unlocked ? c.success : c.textMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${AppStrings.howToEarn}: ${badge.how}',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: Get.back, child: const Text(AppStrings.ok)),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: badge.unlocked ? c.primaryGradient : null,
                color: badge.unlocked ? null : c.cardAlt,
              ),
              child: Icon(
                badge.icon,
                color: badge.unlocked ? c.onPrimary : c.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              badge.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: context.text.labelSmall?.copyWith(
                color: c.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaderRow extends StatelessWidget {
  const _LeaderRow({
    required this.rank,
    required this.name,
    required this.points,
    required this.highlight,
  });
  final int rank;
  final String name;
  final int points;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final medal = rank <= 3;
    return Container(
      color: highlight ? c.accentFocusBg : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: medal ? c.primary : c.cardAlt,
            child: Text(
              '$rank',
              style: TextStyle(
                color: medal ? c.onPrimary : c.textSecondary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: c.textPrimary,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            '$points ${AppStrings.points}',
            style: TextStyle(color: c.primary, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
