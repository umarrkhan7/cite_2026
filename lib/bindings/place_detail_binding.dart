import 'package:get/get.dart';

import '../controllers/place_detail_controller.dart';
import '../repo/reviews_repo.dart';

class PlaceDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlaceDetailController>(
      () => PlaceDetailController(ReviewsRepo()),
    );
  }
}
