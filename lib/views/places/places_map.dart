import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../models/place_model.dart';
import '../../routes/app_routes.dart';
import '../../utils/helpers/context_ext.dart';

/// OpenStreetMap view of the places (no API key needed).
class PlacesMap extends StatelessWidget {
  const PlacesMap({
    super.key,
    required this.places,
    required this.userLat,
    required this.userLng,
  });

  final List<PlaceModel> places;
  final double userLat;
  final double userLng;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(userLat, userLng),
          initialZoom: 14,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.cite2026.cite_2026_app',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: LatLng(userLat, userLng),
                width: 26,
                height: 26,
                child: Container(
                  decoration: BoxDecoration(
                    color: c.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.onPrimary, width: 4),
                    boxShadow: c.primaryGlow,
                  ),
                ),
              ),
              for (final p in places)
                Marker(
                  point: LatLng(p.lat, p.lng),
                  width: 40,
                  height: 40,
                  child: GestureDetector(
                    onTap: () => Get.toNamed(Routes.placeDetail, arguments: p),
                    child: Tooltip(
                      message: p.name,
                      child: Icon(
                        Icons.location_on_rounded,
                        size: 40,
                        color: c.error,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const RichAttributionWidget(
            attributions: [TextSourceAttribution('OpenStreetMap contributors')],
          ),
        ],
      ),
    );
  }
}
