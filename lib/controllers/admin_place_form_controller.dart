import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../models/place_model.dart';
import '../repo/admin_places_repo.dart';
import 'package:latlong2/latlong.dart';

import '../views/admin/location_picker_view.dart';
import '../utils/helpers/snackbar_helper.dart';
import '../utils/strings/app_strings.dart';

class AdminPlaceFormController extends GetxController {
  AdminPlaceFormController(this._repo);
  final AdminPlacesRepo _repo;

  static const categories = [
    AppStrings.library,
    AppStrings.cafe,
    AppStrings.studyCentre,
  ];

  PlaceModel? editing;
  bool get isEdit => editing != null;

  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final lat = RxnDouble();
  final lng = RxnDouble();
  final locationError = RxnString();
  final photoError = RxnString();
  final isDeleting = false.obs;
  final category = AppStrings.studyCentre.obs;
  final photoBytes = Rxn<Uint8List>();
  final existingPhotoUrl = RxnString();
  final isSaving = false.obs;
  String _photoExt = 'jpg';

  @override
  void onInit() {
    super.onInit();
    editing = Get.arguments as PlaceModel?;
    final p = editing;
    if (p != null) {
      nameCtrl.text = p.name;
      addressCtrl.text = p.address;
      descCtrl.text = p.description ?? '';
      lat.value = p.lat;
      lng.value = p.lng;
      if (categories.contains(p.category)) category.value = p.category;
      existingPhotoUrl.value = p.photoUrl;
    }
  }

  Future<void> pickPhoto(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 75,
      );
      if (file == null) return;
      photoBytes.value = await file.readAsBytes();
      photoError.value = null;
      final name = file.name;
      _photoExt = name.contains('.') ? name.split('.').last : 'jpg';
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
  }

  Future<void> chooseOnMap() async {
    final picked = await LocationPickerView.open(
      initial: lat.value == null ? null : LatLng(lat.value!, lng.value!),
    );
    if (picked != null) {
      lat.value = picked.point.latitude;
      lng.value = picked.point.longitude;
      locationError.value = null;
      // Fill the address from the search result if it is still empty.
      if (addressCtrl.text.trim().isEmpty && picked.address != null) {
        addressCtrl.text = picked.address!;
      }
    }
  }

  Future<void> deletePlace() async {
    if (!isEdit) return;
    isDeleting.value = true;
    try {
      await _repo.delete(editing!.adminId);
      Get.back(result: true);
      AppSnackbar.success(AppStrings.placeDeleted);
    } catch (e) {
      AppSnackbar.error(e.toString());
    } finally {
      isDeleting.value = false;
    }
  }

  Future<void> save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final formOk = formKey.currentState?.validate() ?? false;
    final hasPhoto = photoBytes.value != null || existingPhotoUrl.value != null;
    photoError.value = hasPhoto ? null : AppStrings.photoRequired;
    locationError.value = lat.value == null
        ? AppStrings.locationRequired
        : null;
    if (!formOk || !hasPhoto || lat.value == null) return;
    isSaving.value = true;
    try {
      String? url = existingPhotoUrl.value;
      if (photoBytes.value != null) {
        url = await _repo.uploadPhoto(photoBytes.value!, _photoExt);
      }
      if (isEdit) {
        await _repo.update(
          editing!.adminId,
          name: nameCtrl.text,
          address: addressCtrl.text,
          category: category.value,
          lat: lat.value!,
          lng: lng.value!,
          description: descCtrl.text,
          photoUrl: url,
        );
      } else {
        await _repo.create(
          name: nameCtrl.text,
          address: addressCtrl.text,
          category: category.value,
          lat: lat.value!,
          lng: lng.value!,
          description: descCtrl.text,
          photoUrl: url,
        );
      }
      Get.back(result: true);
      AppSnackbar.success(AppStrings.placeSaved);
    } catch (e) {
      AppSnackbar.error(e.toString());
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    addressCtrl.dispose();
    descCtrl.dispose();
    super.onClose();
  }
}
