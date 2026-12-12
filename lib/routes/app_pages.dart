import 'package:get/get.dart';

import '../bindings/admin_binding.dart';
import '../bindings/auth_binding.dart';
import '../bindings/home_binding.dart';
import '../bindings/place_detail_binding.dart';
import '../bindings/splash_binding.dart';
import '../middlewares/auth_middleware.dart';
import '../views/admin/admin_place_form_view.dart';
import '../views/admin/admin_view.dart';
import '../views/auth/login_view.dart';
import '../views/main/main_view.dart';
import '../views/notifications/notifications_view.dart';
import '../views/settings/settings_view.dart';
import '../views/admin/student_detail_view.dart';
import '../views/place_detail/place_detail_view.dart';
import '../views/splash/splash_view.dart';
import 'app_routes.dart';

/// Every screen is registered here with its binding.
class AppPages {
  AppPages._();

  static const String initial = Routes.splash;

  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.home,
      page: () => const MainView(),
      binding: HomeBinding(),
      middlewares: [AuthMiddleware(), StudentMiddleware()],
    ),
    GetPage(
      name: Routes.placeDetail,
      page: () => const PlaceDetailView(),
      binding: PlaceDetailBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.admin,
      page: () => const AdminView(),
      binding: AdminBinding(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: Routes.settings,
      page: () => const SettingsView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.notifications,
      page: () => const NotificationsView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.studentDetail,
      page: () => const StudentDetailView(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: Routes.adminPlaceForm,
      page: () => const AdminPlaceFormView(),
      binding: AdminPlaceFormBinding(),
      middlewares: [AdminMiddleware()],
    ),
  ];
}
