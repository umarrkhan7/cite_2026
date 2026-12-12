import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_controller.dart';
import '../../models/review_model.dart';
import '../../routes/app_routes.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_drawer.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/helpers/dialog_helper.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/bar_chart.dart';
import '../../widgets/review_tile.dart';
import '../../widgets/round_icon_button.dart';
import '../../widgets/section_header.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/state_message.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/star_rating.dart';

/// Admin shell: Dashboard, Places, Reviews, Students. Management only.
class AdminView extends GetView<AdminController> {
  const AdminView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (controller.tab.value != 0) {
          controller.tab.value = 0;
        } else {
          DialogHelper.confirmExit();
        }
      },
      child: Obx(
        () => Scaffold(
          drawer: const AppDrawer(),
          body: SafeArea(
            child: Column(
              children: [
                const _AdminHeader(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: controller.load,
                    child: IndexedStack(
                      index: controller.tab.value,
                      children: const [
                        _DashboardTab(),
                        _PlacesTab(),
                        _ReviewsTab(),
                        _UsersTab(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          extendBody: true,
          bottomNavigationBar: AppBottomNav(
            items: const [
              NavItem(
                Icons.insights_outlined,
                Icons.insights_rounded,
                AppStrings.dashboard,
              ),
              NavItem(
                Icons.place_outlined,
                Icons.place_rounded,
                AppStrings.places,
              ),
              NavItem(
                Icons.rate_review_outlined,
                Icons.rate_review_rounded,
                AppStrings.reviews,
              ),
              NavItem(
                Icons.people_outline_rounded,
                Icons.people_rounded,
                AppStrings.students,
              ),
            ],
            // Nav positions 0,1,[2 = add place],3,4 -> tabs 0,1,-,2,3
            currentIndex: controller.tab.value >= 2
                ? controller.tab.value + 1
                : controller.tab.value,
            centerIndex: 2,
            centerIcon: Icons.add_location_alt_rounded,
            onTap: (i) {
              if (i == 2) {
                controller.openPlaceForm();
              } else {
                controller.tab.value = i > 2 ? i - 1 : i;
              }
            },
          ),
        ),
      ),
    );
  }
}

class _AdminHeader extends GetView<AdminController> {
  const _AdminHeader();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          RoundIconButton(
            icon: Icons.menu_rounded,
            onTap: () => Scaffold.of(context).openDrawer(),
          ),
          const SizedBox(width: 12),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: c.primaryGradient,
            ),
            child: Icon(Icons.admin_panel_settings_rounded, color: c.onPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.adminDashboard,
                  style: context.text.titleLarge?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  controller.adminName,
                  style: TextStyle(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _errorOrLoading(AdminController controller) {
  if (controller.error.value != null) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: StateMessage(
        icon: Icons.cloud_off_rounded,
        message: controller.error.value!,
        isError: true,
        actionLabel: AppStrings.retry,
        onAction: controller.load,
      ),
    );
  }
  if (controller.isLoading.value) {
    return const LinearProgressIndicator();
  }
  return const SizedBox.shrink();
}

class _DashboardTab extends GetView<AdminController> {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Obx(() {
      final valueStyle = context.text.titleLarge?.copyWith(
        color: c.textPrimary,
        fontWeight: FontWeight.w800,
      );
      final fav = controller.topFavourited;
      final rated = controller.topRated;
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          _errorOrLoading(controller),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.people_alt_rounded,
                  iconColor: c.accentFocus,
                  iconBg: c.accentFocusBg,
                  value: Text('${controller.studentCount}', style: valueStyle),
                  label: AppStrings.students,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.timer_rounded,
                  iconColor: c.accentSessions,
                  iconBg: c.accentSessionsBg,
                  value: Text(
                    '${controller.sessionsCount.value}',
                    style: valueStyle,
                  ),
                  label: AppStrings.sessionsCount,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.place_rounded,
                  iconColor: c.accentStreak,
                  iconBg: c.accentStreakBg,
                  value: Text('${controller.places.length}', style: valueStyle),
                  label: AppStrings.places,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.rate_review_rounded,
                  iconColor: c.accentFocus,
                  iconBg: c.accentFocusBg,
                  value: Text(
                    '${controller.reviews.length}',
                    style: valueStyle,
                  ),
                  label: AppStrings.totalReviews,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SectionHeader(
            AppStrings.studentGrowth,
            trailing: Text(
              '+${controller.newThisWeek} ${AppStrings.thisWeekShort}',
              style: TextStyle(color: c.success, fontWeight: FontWeight.w700),
            ),
          ),
          SoftCard(child: SimpleBarChart(bars: controller.studentGrowth)),
          const SizedBox(height: 16),
          const SectionHeader(AppStrings.ratingsBreakdown),
          SoftCard(
            child: SimpleBarChart(
              bars: controller.ratingDistribution,
              height: 140,
              color: c.warning,
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(AppStrings.mostFavourited),
          SoftCard(
            child: fav.isEmpty
                ? Text(AppStrings.noData, style: TextStyle(color: c.textMuted))
                : HorizontalBars(bars: fav),
          ),
          const SizedBox(height: 16),
          const SectionHeader(AppStrings.topRatedPlaces),
          SoftCard(
            child: rated.isEmpty
                ? Text(AppStrings.noData, style: TextStyle(color: c.textMuted))
                : HorizontalBars(bars: rated, valueSuffix: '★'),
          ),
        ],
      );
    });
  }
}

class _PlacesTab extends GetView<AdminController> {
  const _PlacesTab();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Obx(
      () => ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          _errorOrLoading(controller),
          if (controller.places.isEmpty && !controller.isLoading.value)
            const StateMessage(
              icon: Icons.add_location_alt_outlined,
              message: AppStrings.noAdminPlaces,
            ),
          for (final p in controller.places)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Builder(
                builder: (context) {
                  final (avg, count, favs) = controller.statsFor(p);
                  return SoftCard(
                    padding: EdgeInsets.zero,
                    onTap: () => controller.openPlaceForm(p),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (p.photoUrl != null)
                          SizedBox(
                            height: 140,
                            child: Image.network(
                              p.photoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  Container(color: c.cardAlt),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      p.name,
                                      style: context.text.titleMedium?.copyWith(
                                        color: c.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '${p.category} · ${p.address}',
                                maxLines: 2,
                                style: TextStyle(color: c.textSecondary),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  StarRating(value: avg, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    count == 0
                                        ? '-'
                                        : '${avg.toStringAsFixed(1)} ($count)',
                                    style: TextStyle(color: c.textSecondary),
                                  ),
                                  const Spacer(),
                                  Icon(
                                    Icons.favorite_rounded,
                                    size: 16,
                                    color: c.error,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$favs ${AppStrings.favouritesShort}',
                                    style: TextStyle(color: c.textSecondary),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ReviewsTab extends GetView<AdminController> {
  const _ReviewsTab();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Obx(
      () => ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          _errorOrLoading(controller),
          Wrap(
            spacing: 8,
            children: [
              for (final f in ReviewFilter.values)
                ChoiceChip(
                  label: Text(switch (f) {
                    ReviewFilter.all =>
                      '${AppStrings.filterAll} (${controller.reviews.length})',
                    ReviewFilter.visible => AppStrings.filterVisible,
                    ReviewFilter.hidden =>
                      '${AppStrings.filterHidden} (${controller.hiddenCount})',
                  }),
                  selected: controller.filter.value == f,
                  onSelected: (_) => controller.filter.value = f,
                  showCheckmark: false,
                  selectedColor: c.primary,
                  backgroundColor: c.card,
                  side: BorderSide(color: c.border),
                  labelStyle: TextStyle(
                    color: controller.filter.value == f
                        ? c.onPrimary
                        : c.textPrimary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (controller.filtered.isEmpty)
            const StateMessage(
              icon: Icons.rate_review_outlined,
              message: AppStrings.noReviews,
            )
          else
            ...controller.filtered.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ReviewTile(
                  review: r,
                  subtitle: r.placeName,
                  tag: r.isHidden ? AppStrings.hiddenTag : null,
                  trailing: _ModActions(review: r),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ModActions extends GetView<AdminController> {
  const _ModActions({required this.review});
  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton.icon(
            onPressed: () => controller.toggleHidden(review),
            icon: Icon(
              review.isHidden
                  ? Icons.visibility_rounded
                  : Icons.visibility_off_rounded,
            ),
            label: Text(review.isHidden ? AppStrings.show : AppStrings.hide),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: c.error),
            onPressed: () => Get.dialog(
              AlertDialog(
                content: const Text(AppStrings.deleteReviewConfirm),
                actions: [
                  TextButton(
                    onPressed: Get.back,
                    child: const Text(AppStrings.no),
                  ),
                  TextButton(
                    onPressed: () {
                      Get.back();
                      controller.deleteReview(review);
                    },
                    child: const Text(AppStrings.delete),
                  ),
                ],
              ),
            ),
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }
}

class _UsersTab extends GetView<AdminController> {
  const _UsersTab();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Obx(
      () => ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          _errorOrLoading(controller),
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            radius: 18,
            child: TextField(
              onChanged: (v) => controller.userQuery.value = v,
              decoration: InputDecoration(
                hintText: AppStrings.searchUsers,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                prefixIcon: Icon(Icons.search_rounded, color: c.textMuted),
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final u in controller.filteredUsers)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SoftCard(
                padding: const EdgeInsets.all(12),
                onTap: () => Get.toNamed(Routes.studentDetail, arguments: u),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: c.accentFocusBg,
                      backgroundImage: u.avatarUrl == null
                          ? null
                          : NetworkImage(u.avatarUrl!),
                      child: u.avatarUrl == null
                          ? Text(
                              (u.displayName.isEmpty ? u.email : u.displayName)
                                  .characters
                                  .first
                                  .toUpperCase(),
                              style: TextStyle(
                                color: c.accentFocus,
                                fontWeight: FontWeight.w800,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            u.displayName.isEmpty ? u.email : u.displayName,
                            style: TextStyle(
                              color: c.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            u.isActive
                                ? u.email
                                : '${u.email} · ${AppStrings.deactivated}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: c.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${u.points} ${AppStrings.points}',
                          style: TextStyle(
                            color: c.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '🔥 ${u.liveStreak}',
                          style: TextStyle(color: c.textSecondary),
                        ),
                      ],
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
