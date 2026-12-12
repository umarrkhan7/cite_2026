import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../repo/geocode_repo.dart';
import '../../services/location_service.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/strings/app_strings.dart';

class PickedLocation {
  const PickedLocation(this.point, this.address);
  final LatLng point;
  final String? address;
}

/// Map picker: search a place name OR tap the map. Confirm returns the point.
class LocationPickerView extends StatefulWidget {
  const LocationPickerView({super.key, this.initial});
  final LatLng? initial;

  static Future<PickedLocation?> open({LatLng? initial}) async =>
      await Get.to<PickedLocation>(() => LocationPickerView(initial: initial));

  @override
  State<LocationPickerView> createState() => _LocationPickerViewState();
}

class _LocationPickerViewState extends State<LocationPickerView> {
  final _map = MapController();
  final _search = TextEditingController();
  final _geo = GeocodeRepo();
  Timer? _debounce;
  List<GeoResult> _results = [];
  bool _searching = false;
  String? _error;
  LatLng? _picked;
  String? _address;
  LatLng _center = const LatLng(34.1688, 73.2215);

  @override
  void initState() {
    super.initState();
    _picked = widget.initial;
    if (widget.initial != null) {
      _center = widget.initial!;
    } else {
      _goToMe();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _goToMe() async {
    try {
      final p = await Get.find<LocationService>().currentPosition();
      _center = LatLng(p.latitude, p.longitude);
      _map.move(_center, 16);
    } catch (_) {}
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    if (v.trim().length < 3) {
      setState(() => _results = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      setState(() {
        _searching = true;
        _error = null;
      });
      try {
        final r = await _geo.search(
          v.trim(),
          lat: _center.latitude,
          lng: _center.longitude,
        );
        if (mounted) setState(() => _results = r);
      } catch (e) {
        if (mounted) setState(() => _error = e.toString());
      } finally {
        if (mounted) setState(() => _searching = false);
      }
    });
  }

  void _choose(GeoResult r) {
    FocusScope.of(context).unfocus();
    final p = LatLng(r.lat, r.lng);
    setState(() {
      _picked = p;
      _address = r.label;
      _results = [];
      _search.text = r.label;
    });
    _map.move(p, 17);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.chooseLocation)),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 15,
              onTap: (_, point) => setState(() {
                _picked = point;
                _address = null;
                _results = [];
              }),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.cite2026.cite_2026_app',
              ),
              if (_picked != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _picked!,
                      width: 48,
                      height: 48,
                      alignment: Alignment.topCenter,
                      child: Icon(
                        Icons.location_on_rounded,
                        size: 48,
                        color: c.error,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          // ---- Search ----
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: c.softShadow,
                  ),
                  child: TextField(
                    controller: _search,
                    onChanged: _onSearch,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: AppStrings.searchLocation,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      prefixIcon: Icon(Icons.search_rounded, color: c.primary),
                      suffixIcon: _searching
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
                if (_error != null || _results.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    constraints: const BoxConstraints(maxHeight: 260),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: c.softShadow,
                    ),
                    child: _error != null
                        ? Padding(
                            padding: const EdgeInsets.all(14),
                            child: Text(
                              _error!,
                              style: TextStyle(color: c.error),
                            ),
                          )
                        : ListView(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            children: _results
                                .map(
                                  (r) => ListTile(
                                    leading: Icon(
                                      Icons.location_on_outlined,
                                      color: c.primary,
                                    ),
                                    title: Text(
                                      r.label,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: c.textPrimary),
                                    ),
                                    onTap: () => _choose(r),
                                  ),
                                )
                                .toList(),
                          ),
                  ),
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: 150,
            child: FloatingActionButton(
              heroTag: 'me',
              backgroundColor: c.card,
              onPressed: _goToMe,
              child: Icon(Icons.my_location_rounded, color: c.primary),
            ),
          ),
          // ---- Coordinates + confirm ----
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: c.softShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _picked == null
                          ? AppStrings.pickOnMap
                          : (_address ??
                                '${_picked!.latitude.toStringAsFixed(5)}, ${_picked!.longitude.toStringAsFixed(5)}'),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: c.textPrimary),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: _picked == null
                          ? null
                          : () => Get.back(
                              result: PickedLocation(_picked!, _address),
                            ),
                      icon: const Icon(Icons.check_rounded),
                      label: const Text(AppStrings.confirm),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
