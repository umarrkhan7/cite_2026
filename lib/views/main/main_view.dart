import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/home_controller.dart';
import '../../controllers/main_nav_controller.dart';
import '../../controllers/places_controller.dart';
import '../../controllers/progress_controller.dart';
import '../../controllers/timer_controller.dart';
import '../../utils/helpers/dialog_helper.dart';
import '../../utils/strings/app_strings.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_drawer.dart';
import '../chat/chat_sheet.dart';
import '../favourites/favourites_view.dart';
import '../home/home_view.dart';
import '../places/places_view.dart';
import '../progress/progress_view.dart';
import '../timer/timer_view.dart';

/// Shell after login: bottom nav + the five tabs.
class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  final nav = Get.find<MainNavController>();
  late final Worker _tabWorker;
  late final Worker _sessionWorker;

  static const _items = [
    NavItem(Icons.home_outlined, Icons.home_rounded, AppStrings.navHome),
    NavItem(Icons.place_outlined, Icons.place_rounded, AppStrings.navPlaces),
    NavItem(
      Icons.favorite_border_rounded,
      Icons.favorite_rounded,
      AppStrings.navFavourites,
    ),
    NavItem(
      Icons.insights_outlined,
      Icons.insights_rounded,
      AppStrings.navProgress,
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Create the timer early so an unfinished session is restored at launch.
    final timer = Get.find<TimerController>();
    _tabWorker = ever<int>(nav.index, (i) {
      if (i == MainNavController.places) {
        Get.find<PlacesController>().ensureLoaded();
      }
      if (i == MainNavController.progress) {
        Get.find<ProgressController>().load();
      }
      if (i == MainNavController.home) Get.find<HomeController>().load();
    });
    // Refresh dashboard after every completed session.
    _sessionWorker = ever<int>(timer.completedCount, (_) {
      Get.find<HomeController>().load();
    });
  }

  @override
  void dispose() {
    _tabWorker.dispose();
    _sessionWorker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Back button: go to Home tab first, then ask before closing the app.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (nav.index.value != MainNavController.home) {
          nav.changeTab(MainNavController.home);
        } else {
          DialogHelper.confirmExit();
        }
      },
      child: Obx(
        () => Scaffold(
          extendBody: true,
          drawer: const AppDrawer(),
          body: IndexedStack(
            index: nav.index.value,
            children: const [
              HomeView(),
              PlacesView(),
              TimerView(),
              FavouritesView(),
              ProgressView(),
            ],
          ),
          floatingActionButton: const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: ChatBubbleButton(),
          ),
          bottomNavigationBar: AppBottomNav(
            items: _items,
            currentIndex: nav.index.value,
            centerIndex: MainNavController.focus,
            centerIcon: Icons.play_arrow_rounded,
            onTap: nav.changeTab,
          ),
        ),
      ),
    );
  }
}
