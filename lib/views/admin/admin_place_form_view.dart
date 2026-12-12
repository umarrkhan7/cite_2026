import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../controllers/admin_place_form_controller.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/helpers/validators.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/app_button.dart';
import '../../widgets/soft_card.dart';

class AdminPlaceFormView extends GetView<AdminPlaceFormController> {
  const AdminPlaceFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          controller.isEdit ? AppStrings.editPlace : AppStrings.addPlace,
        ),
      ),
      body: Form(
        key: controller.formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ---- Photo ----
            Obx(() {
              final bytes = controller.photoBytes.value;
              final url = controller.existingPhotoUrl.value;
              return SoftCard(
                padding: EdgeInsets.zero,
                onTap: () => _pickSheet(),
                child: SizedBox(
                  height: 180,
                  child: bytes != null
                      ? Image.memory(bytes, fit: BoxFit.cover)
                      : url != null
                      ? Image.network(url, fit: BoxFit.cover)
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo_rounded,
                              size: 42,
                              color: c.primary,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppStrings.addPhoto,
                              style: TextStyle(color: c.textSecondary),
                            ),
                          ],
                        ),
                ),
              );
            }),
            Obx(
              () => controller.photoError.value == null
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 6, left: 12),
                      child: Text(
                        controller.photoError.value!,
                        style: TextStyle(color: c.error, fontSize: 12),
                      ),
                    ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: controller.nameCtrl,
              validator: Validators.name,
              decoration: const InputDecoration(
                labelText: AppStrings.placeName,
                prefixIcon: Icon(Icons.store_rounded),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: controller.addressCtrl,
              validator: Validators.required,
              decoration: const InputDecoration(
                labelText: AppStrings.address,
                prefixIcon: Icon(Icons.location_city_rounded),
              ),
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, box) => DropdownMenu<String>(
                width: box.maxWidth,
                initialSelection: controller.category.value,
                label: const Text(AppStrings.category),
                leadingIcon: const Icon(Icons.category_rounded),
                menuStyle: MenuStyle(
                  backgroundColor: WidgetStatePropertyAll(c.card),
                ),
                dropdownMenuEntries: AdminPlaceFormController.categories
                    .map((e) => DropdownMenuEntry(value: e, label: e))
                    .toList(),
                onSelected: (v) {
                  if (v != null) controller.category.value = v;
                },
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: controller.descCtrl,
              maxLines: 3,
              maxLength: 300,
              decoration: const InputDecoration(
                labelText: AppStrings.description,
              ),
            ),
            const SizedBox(height: 6),
            Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SoftCard(
                    onTap: controller.chooseOnMap,
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: c.primaryGradient,
                          ),
                          child: Icon(
                            Icons.location_on_rounded,
                            color: c.onPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.location,
                                style: TextStyle(
                                  color: c.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                controller.lat.value == null
                                    ? AppStrings.chooseLocation
                                    : '${controller.lat.value!.toStringAsFixed(5)}, ${controller.lng.value!.toStringAsFixed(5)}',
                                style: TextStyle(color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.map_rounded, color: c.primary),
                      ],
                    ),
                  ),
                  if (controller.locationError.value != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 12),
                      child: Text(
                        controller.locationError.value!,
                        style: TextStyle(color: c.error, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => AppButton(
                label: AppStrings.save,
                isLoading: controller.isSaving.value,
                onPressed: controller.save,
              ),
            ),
            if (controller.isEdit) ...[
              const SizedBox(height: 12),
              Obx(
                () => TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: c.error),
                  onPressed: controller.isDeleting.value
                      ? null
                      : () => Get.dialog(
                          AlertDialog(
                            content: const Text(AppStrings.deletePlaceConfirm),
                            actions: [
                              TextButton(
                                onPressed: Get.back,
                                child: const Text(AppStrings.no),
                              ),
                              TextButton(
                                onPressed: () {
                                  Get.back();
                                  controller.deletePlace();
                                },
                                child: const Text(AppStrings.delete),
                              ),
                            ],
                          ),
                        ),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text(AppStrings.deleteLocation),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _pickSheet() {
    final c = Get.context!.colors;
    Get.bottomSheet(
      SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(
              AppStrings.choosePhotoFrom,
              style: TextStyle(
                color: c.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            ListTile(
              leading: Icon(Icons.photo_library_rounded, color: c.primary),
              title: Text(
                AppStrings.gallery,
                style: TextStyle(color: c.textPrimary),
              ),
              onTap: () {
                Get.back();
                controller.pickPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_camera_rounded, color: c.primary),
              title: Text(
                AppStrings.camera,
                style: TextStyle(color: c.textPrimary),
              ),
              onTap: () {
                Get.back();
                controller.pickPhoto(ImageSource.camera);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
      backgroundColor: c.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
  }
}
