import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/place_model.dart';
import '../models/review_model.dart';
import '../repo/reviews_repo.dart';
import '../services/supabase_service.dart';
import '../services/user_service.dart';
import '../utils/helpers/snackbar_helper.dart';
import '../utils/strings/app_strings.dart';
import 'favourites_controller.dart';

class PlaceDetailController extends GetxController {
  PlaceDetailController(this._repo);
  final ReviewsRepo _repo;

  late final PlaceModel place;
  final reviews = <ReviewModel>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final error = RxnString();
  final rating = 0.obs;
  final ratingError = RxnString();
  final formKey = GlobalKey<FormState>();
  final commentCtrl = TextEditingController();

  FavouritesController get favs => Get.find<FavouritesController>();

  double get average => reviews.isEmpty
      ? 0
      : reviews.fold<int>(0, (s, r) => s + r.rating) / reviews.length;

  ReviewModel? get myReview => reviews.firstWhereOrNull(
    (r) => r.userId == SupabaseService.currentUser?.id,
  );

  @override
  void onInit() {
    super.onInit();
    place = Get.arguments as PlaceModel;
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      reviews.assignAll(await _repo.forPlace(place.id));
      final mine = myReview;
      if (mine != null) {
        rating.value = mine.rating;
        commentCtrl.text = mine.comment;
      }
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void setRating(int r) {
    rating.value = r;
    ratingError.value = null;
  }

  Future<void> submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final formOk = formKey.currentState?.validate() ?? false;
    if (rating.value < 1) ratingError.value = AppStrings.selectRating;
    if (!formOk || rating.value < 1) return;
    isSaving.value = true;
    try {
      await _repo.save(
        placeId: place.id,
        placeName: place.name,
        rating: rating.value,
        comment: commentCtrl.text,
        userName:
            Get.find<UserService>().profile.value?.displayName ??
            AppStrings.student,
      );
      AppSnackbar.success(AppStrings.reviewSaved);
      await load();
    } catch (e) {
      AppSnackbar.error(e.toString());
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    commentCtrl.dispose();
    super.onClose();
  }
}
