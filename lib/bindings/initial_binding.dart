import 'package:get/get.dart';

import '../repo/auth_repo.dart';

/// App-wide dependencies that live for the whole session.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthRepo>(AuthRepo(), permanent: true);
  }
}
