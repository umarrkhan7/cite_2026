import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'bindings/initial_binding.dart';
import 'routes/app_pages.dart';
import 'services/app_config.dart';
import 'services/notification_service.dart';
import 'services/supabase_service.dart';
import 'services/theme_service.dart';
import 'utils/strings/app_strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Load SUPABASE_URL / SUPABASE_ANON_KEY from .env
  await AppConfig.load();

  // 2. Initialise Supabase once, before the app starts.
  await SupabaseService.init();

  // 3. Theme mode (system / light / dark), remembered between launches.
  await Get.putAsync<ThemeService>(
    () => ThemeService().init(),
    permanent: true,
  );

  // 4. Local notifications (never blocks start-up if they fail).
  await Get.putAsync<NotificationService>(
    () => NotificationService().init(),
    permanent: true,
  );

  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final themes = Get.find<ThemeService>();
    // Rebuilds the whole app when the accent colour changes.
    return Obx(
      () => GetMaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: themes.lightTheme,
        darkTheme: themes.darkTheme,
        themeMode: themes.mode.value,
        initialBinding: InitialBinding(),
        initialRoute: AppPages.initial,
        getPages: AppPages.routes,
        defaultTransition: Transition.cupertino,
      ),
    );
  }
}
