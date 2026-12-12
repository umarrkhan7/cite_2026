import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../controllers/favourites_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/main_nav_controller.dart';
import '../controllers/notifications_controller.dart';
import '../controllers/places_controller.dart';
import '../controllers/progress_controller.dart';
import '../controllers/timer_controller.dart';
import '../repo/admin_places_repo.dart';
import '../repo/chat_repo.dart';
import '../repo/favourites_repo.dart';
import '../repo/places_repo.dart';
import '../repo/profile_repo.dart';
import '../repo/session_repo.dart';

/// Binding for the main shell (bottom nav) and all five tabs.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<SessionRepo>(SessionRepo());
    Get.lazyPut<ProfileRepo>(() => ProfileRepo(), fenix: true);
    Get.lazyPut<MainNavController>(() => MainNavController());
    Get.lazyPut<HomeController>(() => HomeController(Get.find(), Get.find()));
    Get.lazyPut<TimerController>(() => TimerController(Get.find()));
    Get.lazyPut<ProgressController>(
      () => ProgressController(Get.find(), Get.find()),
    );
    Get.lazyPut<PlacesController>(() => PlacesController(PlacesRepo()));
    Get.put<NotificationsController>(
      NotificationsController(AdminPlacesRepo()),
    );
    Get.put<ChatController>(ChatController(ChatRepo(), Get.find()));
    Get.lazyPut<FavouritesController>(
      () => FavouritesController(FavouritesRepo()),
    );
  }
}
