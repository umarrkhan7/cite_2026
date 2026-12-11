import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../repo/notes_repo.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotesRepo>(() => NotesRepo());
    Get.lazyPut<HomeController>(() => HomeController(Get.find(), Get.find()));
  }
}
