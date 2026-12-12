import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/favourites_controller.dart';
import '../../controllers/places_controller.dart';
import '../../repo/places_repo.dart';
import '../../routes/app_routes.dart';
import '../../services/location_service.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/helpers/format_helper.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/place_tile.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/state_message.dart';
import 'places_filter_sheet.dart';
import 'places_map.dart';

class PlacesView extends GetView<PlacesController> {
  const PlacesView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final favs = Get.find<FavouritesController>();
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.nearbyPlaces,
                    style: context.text.headlineSmall?.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Obx(
                  () => SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.list_rounded),
                        tooltip: AppStrings.list,
                      ),
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.map_rounded),
                        tooltip: AppStrings.map,
                      ),
                    ],
                    selected: {controller.showMap.value},
                    onSelectionChanged: (s) =>
                        controller.showMap.value = s.first,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // ---- Search + filters ----
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Obx(
                    () => controller.showMap.value
                        ? const SizedBox.shrink()
                        : SoftCard(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            radius: 18,
                            child: TextField(
                              controller: controller.searchCtrl,
                              onChanged: controller.onSearch,
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                hintText: AppStrings.searchPlaces,
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: c.textMuted,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Obx(
                  () => GestureDetector(
                    onTap: PlacesFilterSheet.open,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: c.primaryGradient,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: c.primaryGlow,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(Icons.tune_rounded, color: c.onPrimary),
                          if (controller.hasFilters)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: c.warning,
                                  shape: BoxShape.circle,
                                ),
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
          Obx(
            () => controller.customCenter.value == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_city_rounded,
                          size: 16,
                          color: c.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            controller.customCenter.value!.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          // ---- Category pills ----
          SizedBox(
            height: 58,
            child: Obx(
              () => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 4,
                ),
                children: [
                  for (final cat in PlaceCategory.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: _CategoryPill(
                        category: cat,
                        selected: controller.category.value == cat,
                        count:
                            controller.category.value == cat &&
                                !controller.isLoading.value
                            ? controller.visible.length
                            : null,
                        onTap: () => controller.setCategory(cat),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(() {
              // Offline banner when showing cached results.
              final banner =
                  controller.cachedAt.value == null &&
                      controller.warning.value == null
                  ? null
                  : Container(
                      margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: c.warning.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.wifi_off_rounded, color: c.warning),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              controller.cachedAt.value != null
                                  ? '${AppStrings.offlineShowing} ${FormatHelper.time(controller.cachedAt.value!)}'
                                  : controller.warning.value!,
                              style: TextStyle(color: c.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    );

              if (controller.isLoading.value) {
                return LoadingBlock(
                  message: controller.loadingLocation.value
                      ? AppStrings.findingLocation
                      : null,
                );
              }
              if (controller.error.value != null) {
                final isLoc = controller.issue.value == PlacesIssue.location;
                final li = controller.locationIssue.value;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                  children: [
                    StateMessage(
                      icon: isLoc
                          ? Icons.location_off_rounded
                          : controller.issue.value == PlacesIssue.network
                          ? Icons.wifi_off_rounded
                          : Icons.error_outline_rounded,
                      message: controller.error.value!,
                      isError: true,
                      actionLabel: !isLoc
                          ? AppStrings.retry
                          : li == LocationIssue.serviceOff
                          ? AppStrings.turnOnGps
                          : li == LocationIssue.deniedForever
                          ? AppStrings.openSettings
                          : AppStrings.retry,
                      onAction: isLoc
                          ? controller.fixLocation
                          : controller.load,
                    ),
                  ],
                );
              }
              final list = controller.visible;
              if (controller.showMap.value &&
                  controller.userLat.value != null) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
                  child: Column(
                    children: [
                      ?banner,
                      Expanded(
                        child: PlacesMap(
                          places: list,
                          userLat: controller.userLat.value!,
                          userLng: controller.userLng.value!,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.load,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(0, 4, 0, 120),
                  children: [
                    ?banner,
                    if (list.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: StateMessage(
                          icon: Icons.search_off_rounded,
                          message: controller.all.isEmpty
                              ? AppStrings.noPlaces
                              : AppStrings.noSearchResults,
                          actionLabel: AppStrings.retry,
                          onAction: controller.load,
                        ),
                      ),
                    for (final p in list)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                        child: PlaceTile(
                          place: p,
                          isFavourite: favs.isFavourite(p.id),
                          onTap: () =>
                              Get.toNamed(Routes.placeDetail, arguments: p),
                          onFavourite: () => favs.toggle(p),
                          rating: controller.ratingOf(p.id),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.category,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final PlaceCategory category;
  final bool selected;
  final int? count;
  final VoidCallback onTap;

  IconData get _icon => switch (category) {
    PlaceCategory.all => Icons.apps_rounded,
    PlaceCategory.library => Icons.local_library_rounded,
    PlaceCategory.cafe => Icons.local_cafe_rounded,
    PlaceCategory.studyCentre => Icons.school_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
        decoration: BoxDecoration(
          gradient: selected ? c.primaryGradient : null,
          color: selected ? null : c.card,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: selected ? c.primary : c.border),
          boxShadow: selected ? c.primaryGlow : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? c.onPrimary : c.accentFocusBg,
              ),
              child: Icon(_icon, size: 18, color: c.primary),
            ),
            const SizedBox(width: 8),
            Text(
              category.label,
              style: TextStyle(
                color: selected ? c.onPrimary : c.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (selected && count != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: c.onPrimary.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: c.onPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
