import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/notifications_controller.dart';
import '../../routes/app_routes.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/helpers/format_helper.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/state_message.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.notifications),
        actions: [
          TextButton(
            onPressed: controller.markAllRead,
            child: const Text(AppStrings.markAllRead),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: Obx(
          () => ListView(
            padding: const EdgeInsets.all(20),
            children: [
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
                  icon: Icons.notifications_none_rounded,
                  message: AppStrings.noNotifications,
                ),
              for (final p in controller.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SoftCard(
                    color: controller.isUnread(p) ? c.accentFocusBg : null,
                    onTap: () => Get.toNamed(Routes.placeDetail, arguments: p),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 52,
                            height: 52,
                            color: c.cardAlt,
                            child: p.photoUrl == null
                                ? Icon(Icons.place_rounded, color: c.primary)
                                : Image.network(
                                    p.photoUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Icon(
                                      Icons.place_rounded,
                                      color: c.primary,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.newPlaceAdded,
                                style: TextStyle(
                                  color: c.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                p.name,
                                style: TextStyle(
                                  color: c.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${p.category} · ${p.createdAt == null ? '' : '${p.createdAt!.day}/${p.createdAt!.month} ${FormatHelper.time(p.createdAt!)}'}',
                                style: TextStyle(
                                  color: c.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (controller.isUnread(p))
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: c.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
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
