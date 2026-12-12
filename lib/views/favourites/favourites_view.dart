import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/favourites_controller.dart';
import '../../routes/app_routes.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/place_tile.dart';
import '../../widgets/state_message.dart';

class FavouritesView extends GetView<FavouritesController> {
  const FavouritesView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: controller.load,
        child: Obx(
          () => ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            children: [
              Text(
                AppStrings.myFavourites,
                style: context.text.headlineSmall?.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              if (controller.isLoading.value && controller.items.isEmpty)
                const LoadingBlock()
              else if (controller.error.value != null)
                StateMessage(
                  icon: Icons.cloud_off_rounded,
                  message: controller.error.value!,
                  isError: true,
                  actionLabel: AppStrings.retry,
                  onAction: controller.load,
                )
              else if (controller.items.isEmpty)
                const StateMessage(
                  icon: Icons.favorite_border_rounded,
                  message: AppStrings.noFavourites,
                )
              else
                for (final p in controller.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Dismissible(
                      key: ValueKey(p.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        decoration: BoxDecoration(
                          color: c.error,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(Icons.delete_rounded, color: c.onPrimary),
                      ),
                      onDismissed: (_) => controller.toggle(p),
                      child: PlaceTile(
                        place: p,
                        isFavourite: true,
                        onTap: () =>
                            Get.toNamed(Routes.placeDetail, arguments: p),
                        onFavourite: () => controller.toggle(p),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
