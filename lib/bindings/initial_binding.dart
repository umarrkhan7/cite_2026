import 'package:get/get.dart';

import '../repo/auth_repo.dart';
import '../services/location_service.dart';
import '../services/user_service.dart';

/// App-wide dependencies that live for the whole session.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthRepo>(AuthRepo(), permanent: true);
    Get.put<UserService>(UserService(), permanent: true);
    Get.put<LocationService>(LocationService(), permanent: true);
  }
}
