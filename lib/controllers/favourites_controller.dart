import 'package:get/get.dart';

import '../models/place_model.dart';
import '../repo/favourites_repo.dart';
import '../services/location_service.dart';
import '../utils/helpers/geo_helper.dart';
import '../utils/helpers/snackbar_helper.dart';
import '../utils/strings/app_strings.dart';

/// Lives with the main shell so the heart button on any screen stays in sync.
class FavouritesController extends GetxController {
  FavouritesController(this._repo);
  final FavouritesRepo _repo;

  final items = <PlaceModel>[].obs;
  final isLoading = false.obs;
  final error = RxnString();

  bool isFavourite(String placeId) => items.any((p) => p.id == placeId);

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      final list = await _repo.fetch();
      final pos = Get.find<LocationService>().lastPosition;
      items.assignAll(
        pos == null
            ? list
            : list
                  .map(
                    (p) => p.withDistance(
                      GeoHelper.haversine(
                        pos.latitude,
                        pos.longitude,
                        p.lat,
                        p.lng,
                      ),
                    ),
                  )
                  .toList(),
      );
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggle(PlaceModel place) async {
    final was = isFavourite(place.id);
    // Optimistic update, rolled back on error.
    if (was) {
      items.removeWhere((p) => p.id == place.id);
    } else {
      items.insert(0, place);
    }
    try {
      if (was) {
        await _repo.remove(place.id);
        AppSnackbar.info(AppStrings.removedFromFavourites);
      } else {
        await _repo.add(place);
        AppSnackbar.success(AppStrings.addedToFavourites);
      }
    } catch (e) {
      if (was) {
        items.insert(0, place);
      } else {
        items.removeWhere((p) => p.id == place.id);
      }
      AppSnackbar.error(e.toString());
    }
  }
}
