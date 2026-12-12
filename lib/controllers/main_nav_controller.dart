import 'package:get/get.dart';

/// Which bottom-nav tab is showing.
/// 0 Home, 1 Places, 2 Focus (centre button), 3 Favourites, 4 Progress.
class MainNavController extends GetxController {
  static const int home = 0;
  static const int places = 1;
  static const int focus = 2;
  static const int favourites = 3;
  static const int progress = 4;

  final index = home.obs;

  void changeTab(int i) => index.value = i;
  void openFocus() => index.value = focus;
  void openPlaces() => index.value = places;
}
