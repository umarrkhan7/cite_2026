import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/place_detail_controller.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/helpers/geo_helper.dart';
import '../../utils/helpers/snackbar_helper.dart';
import '../../utils/helpers/validators.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/review_tile.dart';
import '../../widgets/section_header.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/star_rating.dart';
import '../../widgets/state_message.dart';

class PlaceDetailView extends GetView<PlaceDetailController> {
  const PlaceDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = controller.place;
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.placeDetails),
        actions: [
          Obx(() {
            final fav = controller.favs.isFavourite(p.id);
            return IconButton(
              tooltip: fav
                  ? AppStrings.removeFromFavourites
                  : AppStrings.addToFavourites,
              onPressed: () => controller.favs.toggle(p),
              icon: Icon(
                fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: fav ? c.error : c.textPrimary,
              ),
            );
          }),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            if (p.photoUrl != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(
                    p.photoUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(color: c.cardAlt),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            // ---- Header card ----
            SoftCard(
              gradient: c.primaryGradient,
              radius: 26,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p.category.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: c.onPrimary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        p.category,
                        style: TextStyle(
                          color: c.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    p.name,
                    style: context.text.headlineSmall?.copyWith(
                      color: c.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    p.address,
                    style: TextStyle(color: c.onPrimary.withValues(alpha: 0.9)),
                  ),
                  const SizedBox(height: 14),
                  Obx(
                    () => Row(
                      children: [
                        if (p.distanceMeters != null) ...[
                          Icon(
                            Icons.near_me_rounded,
                            color: c.onPrimary,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            GeoHelper.format(p.distanceMeters),
                            style: TextStyle(
                              color: c.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 16),
                        ],
                        Icon(Icons.star_rounded, color: c.onPrimary, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          controller.reviews.isEmpty
                              ? '-'
                              : '${controller.average.toStringAsFixed(1)} (${controller.reviews.length})',
                          style: TextStyle(
                            color: c.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: () => _directions(p.lat, p.lng),
              icon: const Icon(Icons.directions_rounded),
              label: const Text(AppStrings.getDirections),
            ),
            if (p.description != null) ...[
              const SizedBox(height: 16),
              SoftCard(
                child: Text(
                  p.description!,
                  style: TextStyle(color: c.textSecondary, height: 1.4),
                ),
              ),
            ],
            if (p.openingHours != null ||
                p.website != null ||
                p.phone != null) ...[
              const SizedBox(height: 16),
              SoftCard(
                child: Column(
                  children: [
                    if (p.openingHours != null)
                      _InfoRow(
                        Icons.schedule_rounded,
                        AppStrings.openingHours,
                        p.openingHours!,
                      ),
                    if (p.phone != null)
                      _InfoRow(Icons.phone_rounded, AppStrings.phone, p.phone!),
                    if (p.website != null)
                      _InfoRow(
                        Icons.language_rounded,
                        AppStrings.website,
                        p.website!,
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            // ---- Review form ----
            SectionHeader(
              controller.myReview == null
                  ? AppStrings.writeReview
                  : AppStrings.yourReview,
            ),
            SoftCard(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(
                      () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StarRating(
                            value: controller.rating.value.toDouble(),
                            size: 34,
                            onChanged: controller.setRating,
                          ),
                          if (controller.ratingError.value != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4, left: 4),
                              child: Text(
                                controller.ratingError.value!,
                                style: TextStyle(color: c.error, fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: controller.commentCtrl,
                      maxLines: 3,
                      maxLength: 500,
                      validator: Validators.review,
                      decoration: const InputDecoration(
                        hintText: AppStrings.reviewHint,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => ElevatedButton(
                        onPressed: controller.isSaving.value
                            ? null
                            : controller.submit,
                        child: controller.isSaving.value
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: c.onPrimary,
                                ),
                              )
                            : const Text(AppStrings.submitReview),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const SectionHeader(AppStrings.reviews),
            Obx(() {
              if (controller.isLoading.value && controller.reviews.isEmpty) {
                return const LoadingBlock();
              }
              if (controller.error.value != null) {
                return StateMessage(
                  icon: Icons.cloud_off_rounded,
                  message: controller.error.value!,
                  isError: true,
                  actionLabel: AppStrings.retry,
                  onAction: controller.load,
                );
              }
              if (controller.reviews.isEmpty) {
                return const StateMessage(
                  icon: Icons.rate_review_outlined,
                  message: AppStrings.noReviews,
                );
              }
              return Column(
                children: controller.reviews
                    .map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ReviewTile(review: r),
                      ),
                    )
                    .toList(),
              );
            }),
          ],
        ),
      ),
    );
  }
}

/// Opens Google Maps (or the phone's maps app) with directions from the
/// current location to the place.
Future<void> _directions(double lat, double lng) async {
  final google = Uri.parse(
    'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving',
  );
  final geo = Uri.parse('geo:$lat,$lng?q=$lat,$lng');
  try {
    if (await launchUrl(google, mode: LaunchMode.externalApplication)) return;
  } catch (_) {}
  try {
    if (await launchUrl(geo, mode: LaunchMode.externalApplication)) return;
  } catch (_) {}
  AppSnackbar.error(AppStrings.mapsFailed);
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: c.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: c.textMuted, fontSize: 12)),
                Text(value, style: TextStyle(color: c.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
