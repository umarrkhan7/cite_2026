import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../models/profile_model.dart';
import '../repo/profile_repo.dart';
import '../routes/app_routes.dart';
import '../utils/helpers/snackbar_helper.dart';
import '../utils/strings/app_strings.dart';
import 'theme_service.dart';

/// Holds the logged-in user's profile (points, streak, goal, role)
/// for the whole app. Refresh after anything that changes it.
class UserService extends GetxService {
  final ProfileRepo _repo = ProfileRepo();
  final profile = Rxn<ProfileModel>();

  bool get isAdmin => profile.value?.isAdmin ?? false;

  Future<ProfileModel?> load({bool applyTheme = true}) async {
    profile.value = await _repo.fetchMine();
    if (applyTheme) applyUserAccent();
    return profile.value;
  }

  /// Switch the app to this user's accent colour.
  void applyUserAccent() {
    if (profile.value != null && Get.isRegistered<ThemeService>()) {
      Get.find<ThemeService>().applyAccent(profile.value!.accent);
    }
  }

  /// Saves the accent on this user's profile and applies it.
  Future<void> setAccent(int i) async {
    Get.find<ThemeService>().applyAccent(i);
    await _repo.updateAccent(i);
    await refreshProfile();
  }

  /// Safe refresh: keeps old data if the network fails.
  Future<void> refreshProfile() async {
    try {
      await load();
    } catch (_) {}
  }

  final uploadingAvatar = false.obs;

  /// Gallery -> Storage (avatars bucket) -> profiles.avatar_url.
  Future<void> pickAvatar() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        imageQuality: 80,
      );
      if (file == null) return;
      uploadingAvatar.value = true;
      final ext = file.name.contains('.') ? file.name.split('.').last : 'jpg';
      await _repo.uploadAvatar(await file.readAsBytes(), ext);
      await refreshProfile();
      AppSnackbar.success(AppStrings.photoUpdated);
    } catch (e) {
      AppSnackbar.error(e.toString());
    } finally {
      uploadingAvatar.value = false;
    }
  }

  void clear() {
    profile.value = null;
    if (Get.isRegistered<ThemeService>()) {
      Get.find<ThemeService>().resetAccent();
    }
  }

  /// Where a logged-in user should land, based on profiles.is_admin.
  String get homeRoute => isAdmin ? Routes.admin : Routes.home;
}
