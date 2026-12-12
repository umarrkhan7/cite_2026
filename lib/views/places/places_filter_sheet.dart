import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/places_controller.dart';
import '../../repo/geocode_repo.dart';
import '../../utils/helpers/context_ext.dart';
import '../../utils/strings/app_strings.dart';

/// Bottom sheet: sort, minimum rating, and search area (GPS or a city).
class PlacesFilterSheet extends StatefulWidget {
  const PlacesFilterSheet({super.key});

  static void open() => Get.bottomSheet(
    const PlacesFilterSheet(),
    isScrollControlled: true,
    backgroundColor: Get.context!.colors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
  );

  @override
  State<PlacesFilterSheet> createState() => _PlacesFilterSheetState();
}

class _PlacesFilterSheetState extends State<PlacesFilterSheet> {
  final ctrl = Get.find<PlacesController>();
  final _geo = GeocodeRepo();
  final _city = TextEditingController();
  Timer? _debounce;
  late PlaceSort _sort = ctrl.sort.value;
  late int _min = ctrl.minRating.value;
  late GeoResult? _center = ctrl.customCenter.value;
  List<GeoResult> _results = [];
  bool _searching = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _city.dispose();
    super.dispose();
  }

  // ignore: unused_element
  void _onCity(String v) {
    _debounce?.cancel();
    if (v.trim().length < 3) {
      setState(() => _results = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      setState(() => _searching = true);
      try {
        final r = await _geo.search(v.trim());
        if (mounted) setState(() => _results = r);
      } catch (_) {
        if (mounted) setState(() => _results = []);
      } finally {
        if (mounted) setState(() => _searching = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget title(String t) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Text(
        t,
        style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w800),
      ),
    );
    Widget option(String label, IconData icon, bool sel, VoidCallback onTap) =>
        GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: sel ? c.primaryGradient : null,
              color: sel ? null : c.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: sel ? c.primary : c.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: sel ? c.onPrimary : c.primary),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: sel ? c.onPrimary : c.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight:
                MediaQuery.of(context).size.height * 0.85 -
                MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: c.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.tune_rounded, color: c.primary),
                    const SizedBox(width: 8),
                    Text(
                      AppStrings.filters,
                      style: context.text.titleLarge?.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => setState(() {
                        _sort = PlaceSort.nearest;
                        _min = 0;
                        _center = null;
                        _city.clear();
                        _results = [];
                      }),
                      child: const Text(AppStrings.reset),
                    ),
                  ],
                ),
                title(AppStrings.sortBy),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    option(
                      AppStrings.nearest,
                      Icons.near_me_rounded,
                      _sort == PlaceSort.nearest,
                      () => setState(() => _sort = PlaceSort.nearest),
                    ),
                    option(
                      AppStrings.topRated,
                      Icons.star_rounded,
                      _sort == PlaceSort.topRated,
                      () => setState(() => _sort = PlaceSort.topRated),
                    ),
                    option(
                      AppStrings.mostReviewed,
                      Icons.forum_rounded,
                      _sort == PlaceSort.mostReviewed,
                      () => setState(() => _sort = PlaceSort.mostReviewed),
                    ),
                  ],
                ),
                title(AppStrings.minRating),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final r in [0, 3, 4, 5])
                      option(
                        r == 0 ? AppStrings.any : '$r+',
                        r == 0
                            ? Icons.all_inclusive_rounded
                            : Icons.star_rounded,
                        _min == r,
                        () => setState(() => _min = r),
                      ),
                  ],
                ),
                title(AppStrings.searchFrom),
                option(
                  AppStrings.myLocation,
                  Icons.my_location_rounded,
                  _center == null,
                  () => setState(() => _center = null),
                ),
                if (_center != null) ...[
                  const SizedBox(height: 8),
                  option(
                    _center!.label,
                    Icons.location_city_rounded,
                    true,
                    () {},
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  controller: _city,
                  readOnly: true,
                  onTap: () async {
                    final r = await Get.to<GeoResult>(
                      () => const CitySearchPage(),
                    );
                    if (r != null) setState(() => _center = r);
                  },
                  decoration: InputDecoration(
                    hintText: AppStrings.cityHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searching
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : null,
                  ),
                ),
                if (_results.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    constraints: const BoxConstraints(maxHeight: 220),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: c.border),
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: [
                        for (final r in _results)
                          ListTile(
                            dense: true,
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
                            onTap: () => setState(() {
                              _center = r;
                              _results = [];
                              _city.clear();
                              FocusScope.of(context).unfocus();
                            }),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    ctrl.applyFilters(
                      sortBy: _sort,
                      min: _min,
                      center: _center,
                    );
                    Get.back();
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text(AppStrings.apply),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-screen city search, so the keyboard never squashes the filter sheet.
class CitySearchPage extends StatefulWidget {
  const CitySearchPage({super.key});

  @override
  State<CitySearchPage> createState() => _CitySearchPageState();
}

class _CitySearchPageState extends State<CitySearchPage> {
  final _geo = GeocodeRepo();
  Timer? _debounce;
  List<GeoResult> _results = [];
  bool _searching = false;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    if (v.trim().length < 3) {
      setState(() => _results = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      setState(() => _searching = true);
      try {
        final r = await _geo.search(v.trim());
        if (mounted) setState(() => _results = r);
      } catch (_) {
        if (mounted) setState(() => _results = []);
      } finally {
        if (mounted) setState(() => _searching = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(title: const Text(AppStrings.searchFrom)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              autofocus: true,
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: AppStrings.cityHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _results.length,
              itemBuilder: (_, i) {
                final r = _results[i];
                return ListTile(
                  leading: Icon(Icons.location_on_outlined, color: c.primary),
                  title: Text(
                    r.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: c.textPrimary),
                  ),
                  onTap: () => Get.back(result: r),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
