import 'package:get/get.dart';

import '../controllers/admin_controller.dart';
import '../controllers/admin_place_form_controller.dart';
import '../repo/admin_places_repo.dart';
import '../repo/profile_repo.dart';
import '../repo/reviews_repo.dart';
import '../repo/session_repo.dart';

class AdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminController>(
      () => AdminController(
        ReviewsRepo(),
        ProfileRepo(),
        SessionRepo(),
        AdminPlacesRepo(),
        Get.find(),
      ),
    );
  }
}

class AdminPlaceFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminPlaceFormController>(
      () => AdminPlaceFormController(AdminPlacesRepo()),
    );
  }
}
